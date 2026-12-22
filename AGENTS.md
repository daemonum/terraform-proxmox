# AGENTS.md — terraform-proxmox

Shared rules for every agent (Claude Code, OpenCode) working in this repo.

## 1. What this repo is
OpenTofu code that provisions Proxmox VMs/LXCs for the homelab. The main one is the `naberius` Talos Kubernetes cluster.
- `modules/proxmox-vm/`, `modules/proxmox-lxc/`: reusable modules (provider `bpg/proxmox`). Use a `nodes` list for per-VM identity and a `settings` object for the shared config.
- `instances/<name>/`: one root module per deployment, each with its own S3 state key.
  - `naberius-cluster`: **production**. CI builds it (`.github/workflows/*-naberius-cluster.yml`).
  - `test-naberius-cluster`: intentionally empty. Do not add files unless asked; a new instance there needs its own backend `key`.
  - `game-client`: Windows 11 gaming VM, follows the `naberius-cluster` layout (SOPS, `bpg/proxmox ~> 0.124.0`, its own CI workflows).
  - `actions-runner`: older instance with `var.*` inputs and pinned old provider versions.
- File layout per instance: `versions.tf` (required_version, providers, backend), `providers.tf`, `data.tf` (sops_file), `locals.tf`, `main.tf` (module calls), `resources.tf`. New instances copy `instances/naberius-cluster/`.

## 2. Tooling
- Every tool is pinned in `mise.toml` (opentofu, sops, tflint, tf-summarize). Run them with `mise exec -- <tool>`.
- Use `tofu`, never `terraform`.
- Use `tofu -chdir=instances/<name> ...` rather than `cd`.

## 3. Conventions
- snake_case for every identifier: resources, modules, variables, locals (enforced by `.tflint.hcl`). Do not copy the UPPER_CASE variables in `actions-runner`.
- Every variable and output gets a `description`.
- Root modules: `required_version = ">= 1.12.0"`, and providers pinned with `~>` (`bpg/proxmox ~> 0.124.0`, `carlpett/sops ~> 1.4.1`, `siderolabs/talos ~> 0.12.0`). Bump a version only when asked, and verify the attributes against the provider docs for that version.
- Modules declare `source` only; root modules pin the versions.
- Comment the *why* of anything hardware-specific (q35 IDE slots, boot order, PCI passthrough).
- Keep VMIDs unique across instances (control plane 110x, workers 111x).

## 4. Secrets
- All secrets live in `.secrets.sops.json` (age, per `.sops.yaml`). Instances read them via `data "sops_file" "secrets"` at `${path.root}/../../.secrets.sops.json`.
- Never write a plaintext secret, IP address, token, key or password into a `.tf`, `.tfvars`, script or commit message. Add a new key with `mise exec -- sops edit .secrets.sops.json`. Never decrypt it to disk.
- After any change, `mise exec -- sops filestatus .secrets.sops.json` must print `{"encrypted":true}`.
- Do not print decrypted values or `tofu output` / `tofu show` of sensitive values into logs or chat.
- Never commit state, plans (`tfplan`, `*.tfplan`, `tfplan.json`), `.terraform/`, `*.tfvars` or `*.tfbackend`.

## 5. Infrastructure access (read-only by default)
- **Forbidden unless the user explicitly says otherwise for that run:** `tofu apply`, `tofu destroy`, `tofu import`, `tofu state rm|mv|push|replace-provider`, `tofu taint|untaint`, `tofu force-unlock`, `tofu init -migrate-state|-reconfigure`, `tofu init -upgrade`, and any write to the Proxmox API (`pvesh`, `qm`, `pct`, UI).
- Production changes go through CI only: PR → merge to `main` → the build workflow plans and applies with `environment: production`. Never run or trigger the destroy workflow.
- A local `tofu plan` needs the SOPS age key and the backend credentials. Run it only when asked, and always with `-lock=false` so it cannot block CI's state lock.
- Every instance must have a unique backend `key`. Two instances sharing a key means a plan/apply in one runs against the other's state.

## 6. Validation (required for every change)
From the repo root, for each instance or module you touched:
```bash
mise exec -- tofu fmt -check -recursive
mise exec -- tflint --chdir=<dir> --config="$PWD/.tflint.hcl" --format=compact
mise exec -- tofu -chdir=<instance> init -backend=false -input=false
mise exec -- tofu -chdir=<instance> validate -no-color
mise exec -- sops filestatus .secrets.sops.json   # if touched
```
- When a module changes, validate **every instance that consumes it** (`grep -rl "modules/<name>" instances/`).
- Known baseline failures (2026-12-06), all in `modules/proxmox-vm`: `fmt` (attribute alignment in `main.tf`, `variables.tf`); `tflint` (no `description` on outputs `vm_names`/`vm_ids`, no `required_version`, no version constraint on `bpg/proxmox`). Do not add new failures. Fix the baseline ones only when asked or when you are already editing that file.
- `.terraform.lock.hcl` files are local-only and gitignored by design. Never commit, `git add -f` or hand-edit one. A local `init` may rewrite them; that is not a change to report.

## 7. Scope discipline
- Touch only the paths in the task. No drive-by refactors, renames or reformatting of other instances.
- Renaming a resource or module address destroys and recreates real VMs. Add a `moved {}` block, and call out the rename explicitly.
- Changes to `disks`, `vm_id`, `target_node`, `clone`, `bios`, `machine` or `efi_disk` can force replacement. Say so in the handoff.
- Do not commit or push unless asked.
