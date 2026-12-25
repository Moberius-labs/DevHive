# Roadmap steps 3 and 4: create the VMs described in vm_types.yml.

locals {
  vm_types = yamldecode(file("${path.module}/../ansible/group_vars/all/vm_types.yml")).vm_types

  # The NAS is a separate resource: it is protected against accidental deletion.
  ordinary = { for name, vm in local.vm_types : name => vm if vm.role != "nas" }
  nas      = { for name, vm in local.vm_types : name => vm if vm.role == "nas" }

  router_address = "${var.internal_prefix}.${local.vm_types.router.host}"
}

resource "proxmox_virtual_environment_vm" "vm" {
  for_each = local.ordinary

  name      = each.key
  node_name = var.node_name
  vm_id     = var.first_vm_id + each.value.host
  tags      = ["cloudlocal", each.value.role]
  on_boot   = true

  # The router starts first: the other VMs need its DNS and gateway.
  startup {
    order = each.value.role == "router" ? 1 : 2
  }

  clone {
    vm_id = var.template_id
    full  = true
  }

  agent {
    enabled = true
  }

  cpu {
    cores = each.value.vcpus
    type  = "host"
  }

  memory {
    dedicated = each.value.memory_mb
  }

  disk {
    datastore_id = var.storage
    interface    = "scsi0"
    size         = each.value.disk_gb
    discard      = "on"
  }

  # The router has a first card on your network; every VM is on the internal one.
  dynamic "network_device" {
    for_each = each.value.role == "router" ? [var.external_bridge, var.internal_bridge] : [var.internal_bridge]
    content {
      bridge = network_device.value
    }
  }

  initialization {
    datastore_id = var.storage

    user_account {
      username = var.admin_user
      keys     = [trimspace(var.ssh_public_key)]
    }

    dns {
      domain  = "cloudlocal.lan"
      servers = each.value.role == "router" ? var.upstream_dns : [local.router_address]
    }

    # One ip_config block per network card, in the same order.
    dynamic "ip_config" {
      for_each = each.value.role == "router" ? [
        { address = var.router_external_address, gateway = var.external_gateway },
        { address = "${local.router_address}/24", gateway = null },
        ] : [
        { address = "${var.internal_prefix}.${each.value.host}/24", gateway = local.router_address },
      ]
      content {
        ipv4 {
          address = ip_config.value.address
          gateway = ip_config.value.gateway
        }
      }
    }
  }
}

resource "proxmox_virtual_environment_vm" "nas" {
  for_each = local.nas

  name      = each.key
  node_name = var.node_name
  vm_id     = var.first_vm_id + each.value.host
  tags      = ["cloudlocal", each.value.role]
  on_boot   = true

  # Terraform refuses to destroy this VM, and therefore its data disk.
  lifecycle {
    prevent_destroy = true
  }

  startup {
    order = 2
  }

  clone {
    vm_id = var.template_id
    full  = true
  }

  agent {
    enabled = true
  }

  cpu {
    cores = each.value.vcpus
    type  = "host"
  }

  memory {
    dedicated = each.value.memory_mb
  }

  disk {
    datastore_id = var.storage
    interface    = "scsi0"
    size         = each.value.disk_gb
    discard      = "on"
  }

  # Data disk, seen in the VM as scsi-0QEMU_QEMU_HARDDISK_drive-scsi1.
  disk {
    datastore_id = var.storage
    interface    = "scsi1"
    size         = var.nas_data_disk_gb
    discard      = "on"
  }

  network_device {
    bridge = var.internal_bridge
  }

  initialization {
    datastore_id = var.storage

    user_account {
      username = var.admin_user
      keys     = [trimspace(var.ssh_public_key)]
    }

    dns {
      domain  = "cloudlocal.lan"
      servers = [local.router_address]
    }

    ip_config {
      ipv4 {
        address = "${var.internal_prefix}.${each.value.host}/24"
        gateway = local.router_address
      }
    }
  }
}
