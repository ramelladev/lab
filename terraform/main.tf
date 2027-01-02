# 1. The cluster object in Rancher: the same thing the UI's Create, Custom writes.
resource "rancher2_cluster_v2" "this" {
  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  rke_config {
    machine_global_config = yamlencode({ cni = "canal" })

    upgrade_strategy {
      control_plane_concurrency = "1"
      worker_concurrency        = "1"
      # delete_empty_dir_data: emptyDir is scratch space that leaves with the pod anyway.
      # Without it a drain refuses the node that runs metrics-server, and the upgrade stops.
      control_plane_drain_options {
        enabled               = true
        delete_empty_dir_data = true
      }
      worker_drain_options {
        enabled               = true
        delete_empty_dir_data = true
      }
    }

    etcd {
      snapshot_schedule_cron = "0 */5 * * *"
      snapshot_retention     = 5
    }
  }
}

# 2. One cloud-init snippet per node: the registration command Rancher generated
#    for this cluster, with the node's roles, run once at first boot (the snippet you wrote by hand).
#    The plain command works because template v2 carries the Rancher CA.
locals {
  registration_command = replace(
    trimspace(rancher2_cluster_v2.this.cluster_registration_token[0].node_command),
    "sudo ", ""
  )
}

resource "proxmox_virtual_environment_file" "register" {
  for_each = var.nodes

  content_type = "snippets"
  datastore_id = var.snippet_datastore_id
  node_name    = each.value.pve_node
  file_mode    = "0600"

  source_raw {
    file_name = "${each.key}.yaml"
    data = templatefile("${path.module}/register.yaml.tftpl", {
      command = local.registration_command
      roles   = join(" ", formatlist("--%s", each.value.roles))
      ansible_branch = var.ansible_branch
      cluster_name   = var.cluster_name
    })
  }
}

# 3. The nodes: clones of template v2 with the three per-node values
#    (address, roles through the snippet, name) and the sizes from the plan.
resource "proxmox_virtual_environment_vm" "node" {
  for_each = var.nodes

  name            = each.key
  description     = "RKE2 node of cluster ${var.cluster_name}, managed by Terraform"
  tags            = ["terraform", var.cluster_name]
  node_name       = each.value.pve_node
  vm_id           = each.value.vm_id
  migrate         = true
  on_boot         = true
  started         = true
  stop_on_destroy = true

  clone {
    node_name = var.proxmox_node
    vm_id = var.template_vm_id
    full  = true
  }

  # The template's shape, restated so the provider does not reset it to its own defaults.
  machine       = "q35"
  bios          = "ovmf"
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = true
  }

  operating_system {
    type = "l26"
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  # The cloned disk, resized (same interface as the template's scsi0).
  disk {
    interface    = "scsi0"
    datastore_id = var.datastore_id
    size         = each.value.disk_gb
    discard      = "on"
    ssd          = true
    file_format  = "raw"
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
    vlan_id = each.value.vlan_id
  }

  serial_device {}

  vga {
    type = "serial0"
  }

  # What the Cloud-Init tab holds, plus the snippet as vendor data.
  initialization {
    datastore_id = var.datastore_id
    interface    = "ide2"

    dns {
      servers = var.dns_servers
    }

    ip_config {
      ipv4 {
        address = "${each.value.address}/${each.value.cidr}"
        gateway = var.gateway
      }
    }

    user_account {
      username = var.node_user
      keys     = [for k in split("\n", trimspace(file("${path.module}/${var.authorized_keys_file}"))) : k if k != ""]
    }

    vendor_data_file_id = proxmox_virtual_environment_file.register[each.key].id
  }
}

# 4. Wait until Rancher reports the cluster Active, then write its kubeconfig into the project. We need this to verify if the cluster really works.
# Without it, terraform reports success on a cluster that doesn't exist yet.
resource "rancher2_cluster_sync" "this" {
  cluster_id = rancher2_cluster_v2.this.cluster_v1_id

  depends_on = [proxmox_virtual_environment_vm.node]

  timeouts {
    create = "20m"
  }
}

resource "local_sensitive_file" "kubeconfig" {
  content         = rancher2_cluster_sync.this.kube_config
  filename        = "${path.module}/../kubeconfig/${var.cluster_name}.yaml"
  file_permission = "0600"
}
