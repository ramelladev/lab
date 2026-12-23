variable "cluster_name" {
  description = "Must match the cluster stage: selects the kubeconfig and kubernetes/clusters/<name>."
  type        = string
  default     = "ramelladev"
}

variable "git_token" {
  description = "Token with read access to the repo. Set with TF_VAR_git_token."
  type        = string
  sensitive   = true
}

variable "sops_age_key" {
  description = "Age private key that can decrypt this cluster's secrets. Set with TF_VAR_sops_age_key."
  type        = string
  sensitive   = true
}

variable "bootstrap_revision" {
  description = "Bump to force the bootstrap job to run again."
  type        = number
  default     = 1
}
