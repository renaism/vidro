terraform {
  required_version = ">= 1.13.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.122.0"
    }
  }
}

locals {
  default_hostname     = "ct-${var.vm_id}"
  default_ipv4_address = "${cidrhost("${var.initialization.ip_config.ipv4.gateway}/24", var.vm_id)}/24"

  hostname     = coalesce(var.initialization.hostname, local.default_hostname)
  ipv4_address = coalesce(var.initialization.ip_config.ipv4.address, local.default_ipv4_address)

  ipv4_gateway = local.ipv4_address == "dhcp" ? null : var.initialization.ip_config.ipv4.gateway
}

resource "proxmox_virtual_environment_container" "this" {
  node_name   = var.node_name
  vm_id       = var.vm_id
  description = var.description
  tags        = concat(["managed.opentofu"], var.tags)

  unprivileged  = var.unprivileged
  start_on_boot = var.start_on_boot

  cpu {
    architecture = var.cpu.architecture
    cores        = var.cpu.cores
  }

  memory {
    dedicated = var.memory.dedicated
    swap      = var.memory.swap
  }

  disk {
    datastore_id = var.disk.datastore_id
    size         = var.disk.size
  }

  dynamic "mount_point" {
    for_each = var.mount_points
    content {
      volume = mount_point.value.volume
      path   = mount_point.value.path
    }
  }

  dynamic "device_passthrough" {
    for_each = var.devices
    content {
      path = device_passthrough.value.path
    }
  }

  features {
    nesting = var.features.nesting
    keyctl  = var.features.keyctl
  }

  operating_system {
    template_file_id = var.operating_system.template_file_id
    type             = var.operating_system.type
  }

  initialization {
    hostname = local.hostname

    ip_config {
      ipv4 {
        address = local.ipv4_address
        gateway = local.ipv4_gateway
      }
    }

    dns {
      domain  = var.initialization.dns.domain
      servers = var.initialization.dns.servers
    }

    user_account {
      keys = var.initialization.user_account.keys
    }
  }

  network_interface {
    name = "eth0"
  }

  dynamic "idmap" {
    for_each = var.idmaps
    content {
      type         = idmap.value.type
      container_id = idmap.value.container_id
      host_id      = idmap.value.host_id
      size         = idmap.value.size
    }
  }
}
