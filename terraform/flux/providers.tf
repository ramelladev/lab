# Uses the kubeconfig written by the cluster stage (terraform/).
provider "kubernetes" {
  config_path = local.kubeconfig
}

provider "helm" {
  kubernetes = {
    config_path = local.kubeconfig
  }
}
