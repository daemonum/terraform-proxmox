provider "proxmox" {
  endpoint  = ephemeral.vault_kv_secret_v2.proxmox.data["endpoint"]
  api_token = ephemeral.vault_kv_secret_v2.proxmox.data["api_token"]
  insecure  = true
  ssh {
    username    = "root"
    private_key = ephemeral.vault_kv_secret_v2.proxmox.data["private_key"]
  }
}

provider "vault" {
  address = "http://vault-01.local.daemonum.net:8200"
}
