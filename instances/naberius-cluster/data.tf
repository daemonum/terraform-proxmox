# Decrypted SOPS secrets for provider credentials, network settings and Talos image settings.
data "sops_file" "secrets" {
  source_file = "${path.root}/../../.secrets.sops.json"
}
