resource "proxmox_virtual_environment_container" "tailscale" {
  node_name     = "topton"
  vm_id         = 104
  description   = "Managed by Terraform."
  unprivileged  = true
  started       = true
  start_on_boot = true
  protection    = true

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      initialization[0].user_account,
      operating_system[0].template_file_id,
    ]
  }

  cpu {
    architecture = "amd64"
    cores        = 1
  }

  memory {
    dedicated = 512
    swap      = 0
  }

  features {
    nesting = true
    keyctl  = true
  }

  disk {
    datastore_id = "local-zfs"
    size         = 4
  }

  network_interface {
    name        = "eth0"
    bridge      = "vmbr1"
    vlan_id     = 10
    mac_address = "BC:24:11:DD:13:AC"
  }

  initialization {
    hostname = "tailscale"

    dns {
      servers = ["192.168.10.1"]
    }

    ip_config {
      ipv4 {
        address = "192.168.10.9/24"
        gateway = "192.168.10.1"
      }

      ipv6 {
        address = "manual"
      }
    }

    user_account {
      keys = var.container_ssh_public_keys
    }
  }

  operating_system {
    template_file_id = proxmox_download_file.debian_lxc.id
    type             = "debian"
  }

  device_passthrough {
    path = "/dev/net/tun"
  }

  startup {
    order = 5
  }
}
