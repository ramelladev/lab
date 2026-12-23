output "cluster_id" {
  description = "Rancher's id for the cluster (the c-m-... namespace on the local cluster)."
  value       = rancher2_cluster_v2.this.cluster_v1_id
}

output "nodes" {
  description = "VM id and address per node."
  value       = { for name, n in var.nodes : name => { vm_id = n.vm_id, address = n.address, roles = n.roles } }
}

output "registration_command" {
  description = "The plain registration command Rancher generated (carries the cluster token)."
  value       = local.registration_command
  sensitive   = true
}

output "kubeconfig_path" {
  value = local_sensitive_file.kubeconfig.filename
}
