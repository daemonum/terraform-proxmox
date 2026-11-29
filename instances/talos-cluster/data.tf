data "sops_file" "servers" {
  source_file = "${path.root}/../../.secrets/servers.sops.json"
}

data "sops_file" "k8s_naberius" {
  source_file = "${path.root}/../../.secrets/k8s-naberius.sops.json"
}
