module "ct_105_cloudbox" {
  source = "./modules/container"

  node_name   = "vidro"
  description = <<-EOT
    # Cloudbox
    Manage cloud file management using WebDAV.

    ### Configs
    OpenTofu: [ct_105_cloudbox.tf](https://git.vidro.renaism.com/renaism/vidro/src/branch/main/opentofu/ct_105_cloudbox.tf)

    Ansible: [ct_105_cloudbox.yml](https://git.vidro.renaism.com/renaism/vidro/src/branch/main/ansible/playbooks/ct_105_cloudbox.yml)
    EOT
  vm_id       = 105
  tags        = ["os.debian", "service.multi", "type.storage"]

  start_on_boot = true

  cpu = {
    cores = 2
  }

  memory = {
    dedicated = 512
    swap      = 512
  }

  disk = {
    datastore_id = "pve"
    size         = 2
  }

  mount_points = [
    {
      volume = "/fpool/cntbox/data/filebrowser"
      path   = "/data/filebrowser"
    },
    {
      volume = "/fpool/cloudbox",
      path   = "/mnt/cloudbox"
    }
  ]

  devices = [
    {
      path = "/dev/net/tun"
    }
  ]

  operating_system = {
    template_file_id = proxmox_download_file.tmpl_debian_13.id
    type             = "debian"
  }

  initialization = {
    hostname = "cloudbox"
    user_account = {
      keys = [var.ansible_ssh_public_key]
    }
  }

  idmaps = [
    {
      type         = "uid"
      container_id = 0
      host_id      = 100000
      size         = 165536
    },
    {
      type         = "gid"
      container_id = 0
      host_id      = 100000
      size         = 165536
    }
  ]
}
