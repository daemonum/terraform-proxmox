data "vault_kv_secret_v2" "servers" {
  mount = "kv"
  name  = "servers/"
}

ephemeral "vault_kv_secret_v2" "proxmox" {
  mount = "kv"
  name  = "proxmox"
}

data "vault_kv_secret_v2" "omni" {
  mount = "kv"
  name  = "omni"
}

data "vault_kv_secret_v2" "k8s01" {
  mount = "kv"
  name  = "k8s01"
}

