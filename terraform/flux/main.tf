locals {
  repo_root  = abspath("${path.module}/../..")
  kubeconfig = "${local.repo_root}/kubeconfig/${var.cluster_name}.yaml"
}

# Owned here so that Rancher's metadata does not show as drift.
resource "kubernetes_namespace_v1" "bootstrap" {
  metadata {
    name = "flux-operator-bootstrap"
  }

  lifecycle {
    ignore_changes = [metadata[0].annotations, metadata[0].labels]
  }
}

module "flux" {
  source  = "controlplaneio-fluxcd/flux-operator-bootstrap/kubernetes"
  version = "0.10.0"

  depends_on = [kubernetes_namespace_v1.bootstrap]

  revision                   = var.bootstrap_revision
  create_bootstrap_namespace = false

  gitops_resources = {
    instance_yaml = file("${local.repo_root}/kubernetes/clusters/${var.cluster_name}/flux-system/flux-instance.yaml")
  }

  managed_resources = {
    secrets_yaml = join("\n---\n", [
      # Git credentials, referenced by FluxInstance spec.sync.pullSecret
      yamlencode({
        apiVersion = "v1"
        kind       = "Secret"
        metadata   = { name = "flux-system" }
        stringData = {
          username = "git"
          password = var.git_token
        }
      }),
      # SOPS decryption key, referenced by Kustomization spec.decryption
      yamlencode({
        apiVersion = "v1"
        kind       = "Secret"
        metadata   = { name = "sops-age" }
        stringData = {
          "age.agekey" = var.sops_age_key
        }
      }),
    ])
  }
}
