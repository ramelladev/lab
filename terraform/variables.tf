variable "cluster_name" {
  description = "Name of the RKE2 custom cluster in Rancher; also the prefix of the node snippets."
  type        = string
  default     = "exercitus"
}

variable "kubernetes_version" {
  description = "RKE2 version as Rancher lists it (Rancher 2.15 certifies 1.34 to 1.36)."
  type        = string
  default     = "v1.35.10+rke2r1"
}

variable "proxmox_node" {
  description = "Proxmox node name."
  type        = string
}

variable "proxmox_node_address" {
  description = "Address the provider uses for the SSH upload of snippets."
  type        = string
}

variable "template_vm_id" {
  description = "The cloud-init template every node is cloned from (template v2: guest agent, Rancher CA, net.ifnames=0)."
  type        = number
  default     = 9001
}

variable "datastore_id" {
  description = "Datastore for the cloned disks and the cloud-init drive."
  type        = string
  default     = "local-lvm"
}

variable "snippet_datastore_id" {
  description = "Datastore that allows Snippets (Datacenter, Storage, local, Content)."
  type        = string
  default     = "local"
}

variable "gateway" {
  type = string
}

variable "dns_servers" {
  type    = list(string)
  default = ["1.1.1.1"]
}

variable "node_user" {
  description = "The cloud-init user on every node."
  type        = string
}

variable "authorized_keys_file" {
  description = "Public keys installed for node_user, one per line."
  type        = string
  default     = "authorized_keys"
}

variable "nodes" {
  description = "The cluster's nodes: VM id, address from the address plan, Rancher roles. Three things change per node; everything else is the template."
  type = map(object({
    pve_node = string
    vm_id   = number
    vlan_id = optional(number, 1)
    address = string
    cidr    = optional(number, 24)
    roles   = list(string)
    cores   = optional(number, 2)
    memory  = optional(number, 4096)
    disk_gb = optional(number, 40)
  }))
}
variable "ansible_branch" {
  type    = string
  default = "main"
}
