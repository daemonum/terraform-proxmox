# Decrypted SOPS secrets used for provider credentials and network settings.
data "sops_file" "secrets" {
  source_file = "${path.root}/../../.secrets.sops.json"
}
