# terraform-proxmox

OpenTofu code for my homelab's Proxmox VE cluster. Its main job is the **`naberius`** cluster: a highly available Talos Linux Kubernetes cluster spread over three physical hypervisors. The repo runs like a small production platform. Every change goes through a pull request, plans are reviewed before they are applied, secrets are encrypted in git, and a scheduled job checks for drift every week.

[![OpenTofu](https://img.shields.io/badge/OpenTofu-1.12-FFDA18?logo=opentofu&logoColor=black)](https://opentofu.org)
[![Proxmox](https://img.shields.io/badge/Proxmox_VE-bpg%2Fproxmox_0.124-E57000?logo=proxmox&logoColor=white)](https://registry.terraform.io/providers/bpg/proxmox/latest)
[![Talos](https://img.shields.io/badge/Talos_Linux-immutable_k8s_OS-FF7300)](https://www.talos.dev)
[![SOPS](https://img.shields.io/badge/secrets-SOPS%20%2B%20age-2E7D32)](https://github.com/getsops/sops)

---

## Highlights

| Area | What's in place |
| --- | --- |
| **Infrastructure as code** | Reusable `proxmox-vm` and `proxmox-lxc` modules with typed `object()` interfaces and sensible defaults. Each deployment is a thin root module under `instances/`. |
| **Kubernetes platform** | 3 control-plane and 3 worker Talos VMs, one of each per hypervisor, so losing a host never costs quorum. A GPU worker with PCIe passthrough is staged and ready to enable. |
| **GitOps delivery** | PR → validate → merge → plan → apply the *same saved plan* behind a GitHub `production` environment gate. |
| **Secrets** | No credentials in HCL or CI variables. IPs, API tokens and Talos image schematics live in a SOPS/age-encrypted file that OpenTofu reads at plan time. |
| **State** | Remote S3 state on a self-hosted S3-compatible object store (RustFS), with native lockfile locking and one state key per instance. |
| **Drift detection** | A weekly `tofu plan -detailed-exitcode` opens a GitHub issue when drift appears, comments on it while it persists, and closes it once the drift is gone. |
| **Reproducible tooling** | Every CLI (OpenTofu, SOPS, TFLint, tf-summarize) is pinned in `mise.toml`, so laptops and CI run identical versions. |
| **Policy as lint** | TFLint `recommended` preset, plus enforced snake_case naming, documented variables and outputs, and a required `required_version`. |

---

## Architecture

```mermaid
flowchart LR
    subgraph git["GitHub"]
        repo["terraform-proxmox"]
        sops[".secrets.sops.json<br/>(age-encrypted)"]
    end

    subgraph ci["GitHub Actions"]
        gh["ubuntu-latest<br/>fmt · tflint · validate<br/>(no secrets)"]
        sh["self-hosted runner (LXC)<br/>plan · apply · drift"]
    end

    s3[("RustFS S3 backend<br/>state + lockfile")]
    factory["Talos Image Factory"]

    subgraph pve["Proxmox VE cluster"]
        direction TB
        bael["bael<br/>cp-01 · wk-01"]
        beleth["beleth<br/>cp-02 · wk-02"]
        belial["belial<br/>cp-03 · wk-03"]
        paimon["paimon<br/>wk-04 (GPU, staged)"]
    end

    repo --> gh --> sh
    sops -. decrypted in-memory .-> sh
    sh <--> s3
    sh -->|bpg/proxmox API| pve
    factory -->|per-node ISO download| pve
```

### The `naberius` cluster

| Role | Count | vCPU | RAM | Disks | Placement |
| --- | --- | --- | --- | --- | --- |
| Control plane | 3 | 4 | 16 GiB | 100 GB OS | one per host: `bael`, `beleth`, `belial` |
| Worker | 3 | 8 | 32 GiB | 100 GB OS + 900 GB data | one per host: `bael`, `beleth`, `belial` |
| GPU worker *(staged)* | 1 | 4 | 16 GiB | 100 GB OS + 400 GB data | `paimon`, NVIDIA PCIe passthrough |

That comes to **36 vCPU, 144 GiB RAM and ~3.3 TB** of ZFS-backed storage provisioned from about 100 lines of locals.

Nodes boot a **Talos Image Factory** ISO, built from a schematic ID kept in SOPS, so system extensions are pinned and reproducible. OpenTofu downloads the ISO onto each hypervisor that needs it (`proxmox_download_file`, `for_each` over the set of target hosts) before any VM is created. A separate NVIDIA schematic covers the GPU node. Network identity (static IPs, gateway) reaches the VMs through a NoCloud drive.

---

## Delivery pipeline

```mermaid
sequenceDiagram
    autonumber
    actor Dev
    participant PR as Pull request
    participant GH as GitHub-hosted runner
    participant SH as Self-hosted runner
    participant Env as production environment
    participant PVE as Proxmox

    Dev->>PR: open PR (instances/naberius-cluster/**)
    PR->>GH: tflint · tofu fmt -check · validate
    Note over GH: No secrets. Safe for untrusted code.
    Dev->>PR: merge to main
    PR->>SH: tofu plan -out=tfplan
    SH-->>PR: tf-summarize table of changed resources in job summary
    SH->>Env: request approval
    Env-->>SH: approved
    SH->>PVE: tofu apply tfplan (the exact reviewed plan)
```

Design choices behind the workflows:

- **Secrets never reach PR jobs.** Validation runs on GitHub-hosted runners without credentials. The SOPS age key and backend credentials are used only by jobs on a self-hosted runner inside the lab network, provisioned from this repo (`instances/actions-runner`). Plan/apply and destroy only run from `main` (both workflows check the branch), and the scheduled drift check runs on `main`.
- **Apply what was reviewed.** The plan job uploads its binary plan as a short-lived artifact (1-day retention, keyed by run ID and attempt). The apply job downloads that file and applies it, so nothing is re-planned between review and apply.
- **One writer at a time.** Build, drift and destroy share the concurrency group `naberius-production-state` with `cancel-in-progress: false`. On top of the backend lockfile, this keeps production state runs strictly in order and never kills one halfway through.
- **Readable plans.** `tf-summarize` writes only the table of changed resources to the job summary. The saved plan is encrypted with the repository secret `TF_PLAN_PASSPHRASE` (a repository-level secret, at least 16 characters).
- **Destroy needs two keys.** The teardown workflow runs only from `main`, only when the operator types `DESTROY-NABERIUS`, and only after `production` environment approval.
- **Path filters.** CI runs only when the production instance, the tool pins or the lint config change. Edits to unrelated instances don't trigger production plans.

### Drift detection

`drift-naberius-cluster.yml` runs every Monday at 09:00 UTC:

| `tofu plan` exit code | Result |
| --- | --- |
| `0`: no changes | Closes any open drift issue with a "resolved" comment |
| `2`: drift | Opens the issue *Drift detected: naberius-cluster*, or comments on the existing one, then fails the run |
| `1`: error | Fails the run without touching issues |

Out-of-band changes, such as a hand edit in the Proxmox UI, show up as a tracked issue within a week instead of surprising the next deploy.

---

## Repository layout

```
.
├── modules/
│   ├── proxmox-vm/          # QEMU VMs: UEFI/q35, cloud-init, multi-disk, PCIe passthrough, clone or ISO boot
│   └── proxmox-lxc/         # LXC containers: unprivileged by default, nesting, template-based
├── instances/
│   ├── naberius-cluster/    # Production Talos k8s cluster (CI-managed)
│   ├── actions-runner/      # Self-hosted GitHub Actions runner (LXC) + Ansible bootstrap
│   ├── game-client/         # GPU-passthrough Arch Linux VM
│   └── test-naberius-cluster/  # Planned staging copy of naberius (not yet created)
├── .github/workflows/       # build · drift · destroy
├── .secrets.sops.json       # age-encrypted values (IPs, API tokens, Talos schematics)
├── .sops.yaml               # SOPS creation rules
├── .tflint.hcl              # Lint policy
├── mise.toml                # Pinned toolchain
└── AGENTS.md                # Guardrails for AI coding agents working in this repo
```

Every instance follows the same file layout: `versions.tf` (version pins and backend), `providers.tf`, `data.tf` (SOPS), `locals.tf`, `main.tf` (module calls) and `resources.tf`. A new deployment starts as a copy of `naberius-cluster`.

---

## Module design

Both modules split **identity** from **configuration**:

```hcl
module "naberius_worker" {
  source = "../../modules/proxmox-vm"

  # Per-VM identity: where it runs, its VMID, its name
  nodes = [
    { target_node = "bael",   vm_id = 1111, hostname_suffix = "wk-01" },
    { target_node = "beleth", vm_id = 1112, hostname_suffix = "wk-02" },
    { target_node = "belial", vm_id = 1113, hostname_suffix = "wk-03" },
  ]

  # Everything the group shares: sizing, disks, boot, network
  settings = local.worker_settings
}
```

- **Typed, defaulted interface.** `settings` is a single `object()` with `optional(..., default)` attributes. Callers state only what differs from the defaults (UEFI/OVMF, q35, `host` CPU, virtio NIC, QEMU agent on).
- **Composition through `merge()`.** Shared `base_settings` (gateway, boot order, EFI disk, NoCloud interface) are merged into the control, worker and GPU profiles. A cross-cutting change is made once.
- **Optional features as `dynamic` blocks.** `cdrom`, `clone`, `hostpci` and cloud-init `user_account` appear only when configured, so one module covers ISO-booted Talos nodes, template clones and GPU passthrough VMs.
- **Hardware quirks documented in code.** For example, q35 exposes only `ide0` and `ide2`, so the NoCloud drive is pinned to `ide0` to leave `ide2` free for the Talos ISO.
- **Safe lifecycle defaults.** `stop_on_destroy` defaults to true, and `ignore_changes` on cloud-init user accounts stops credential rotation from forcing a VM rebuild.

[proxmox-vm](modules/proxmox-vm/README.md) and [proxmox-lxc](modules/proxmox-lxc/README.md) document every input and default.

---

## Secrets management

```hcl
data "sops_file" "secrets" {
  source_file = "${path.root}/../../.secrets.sops.json"
}

provider "proxmox" {
  endpoint  = data.sops_file.secrets.data["proxmox_api_url"]
  api_token = join("=", [
    data.sops_file.secrets.data["proxmox_api_user"],
    data.sops_file.secrets.data["proxmox_api_token"],
  ])
}
```

- One encrypted source of truth (age recipient in `.sops.yaml`). It is versioned and diffable, and no external secret store has to be online for a plan.
- CI holds exactly one secret for decryption (`SOPS_AGE_KEY`) plus the backend credentials.
- `.gitignore` blocks state, plan files, `.terraform/`, `*.tfvars`, `*.tfbackend` and CLI credential files, so nothing sensitive can be committed by accident.

---

## Working locally

```bash
# Toolchain (OpenTofu, SOPS, TFLint, tf-summarize) at pinned versions
mise install

# The same checks CI runs, with no credentials needed
mise exec -- tofu fmt -check -recursive
mise exec -- tflint --chdir=instances/naberius-cluster --config="$PWD/.tflint.hcl" --format=compact
mise exec -- tofu -chdir=instances/naberius-cluster init -backend=false -input=false
mise exec -- tofu -chdir=instances/naberius-cluster validate

# Edit secrets in place, never decrypted to disk
mise exec -- sops edit .secrets.sops.json
mise exec -- sops filestatus .secrets.sops.json   # → {"encrypted":true}
```

Production changes go through CI, not a laptop. If a local plan is needed, it runs with `-lock=false` so it can never hold the state lock that CI is waiting for.

---

## Working with AI agents

[`AGENTS.md`](AGENTS.md) holds the rules every coding agent in this repo follows. Infrastructure access is read-only by default. `apply`, `destroy`, `import` and `state` surgery are forbidden unless explicitly authorised. Plaintext secrets are never allowed. Address renames need `moved {}` blocks. Attribute changes that force replacement (`vm_id`, `disks`, `bios`, `efi_disk`…) must be called out. Every change must pass a fixed validation checklist, with known baseline failures listed so that new regressions stand out. The same discipline I'd expect from a human contributor, written down so it can be enforced.

---

## Roadmap

- [ ] Enable the `paimon` GPU worker once PCIe passthrough is finalised on the host.
- [ ] Move `actions-runner` and `game-client` onto the SOPS pattern and current provider pins. They predate it and still take `var.*` inputs on older `bpg/proxmox` releases.
- [ ] Clear the remaining `proxmox-vm` lint baseline (output descriptions, module `required_version`).
- [ ] Manage Talos machine config and bootstrap with `siderolabs/talos` so the whole path from VM to cluster lives in one plan.
- [ ] Stand up `test-naberius-cluster` as a staging environment with its own state key, and promote changes through it.
- [ ] Run PR plans on the self-hosted runner for same-repo branches so reviewers see the diff before merging.
- [ ] Move CI secrets into a `production` environment limited to `main`, and add a branch check to manual drift runs.
