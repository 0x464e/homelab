resource "proxmox_virtual_environment_vm" "docker" {
  node_name = "pve"
  vm_id     = 101
  name      = "Docker"

  bios                = "ovmf"
  machine             = "q35"
  keyboard_layout     = "fi"
  scsi_hardware       = "virtio-scsi-pci"
  boot_order          = ["scsi0"]
  started             = true
  on_boot             = true
  protection          = true
  reboot_after_update = true

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      disk[0].import_from,
    ]
  }

  operating_system {
    type = "l26"
  }

  agent {
    enabled = true

    wait_for_ip {
      disabled = true
    }
  }

  cpu {
    cores = 12
    type  = "host"
  }

  memory {
    dedicated = 24576
  }

  startup {
    order    = 2
    up_delay = 30
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
    queues = 4
  }

  disk {
    interface    = "scsi0"
    datastore_id = "local-zfs"
    import_from  = proxmox_download_file.debian_cloud.id
    file_format  = "raw"
    size         = 256
    discard      = "on"
    ssd          = true
  }

  efi_disk {
    datastore_id      = "local-zfs"
    type              = "4m"
    pre_enrolled_keys = false
  }

  serial_device {
    device = "socket"
  }

  hostpci {
    device  = "hostpci0"
    mapping = "RTX-2070S"
    pcie    = true
    rombar  = false
    xvga    = true
  }

  initialization {
    datastore_id = "local-zfs"
    interface    = "scsi1"
    upgrade      = false

    dns {
      servers = ["192.168.10.1"]
    }

    ip_config {
      ipv4 {
        address = "192.168.10.6/24"
        gateway = "192.168.10.1"
      }
    }

    user_account {
      username = "otto"
      keys     = var.ansible_ssh_public_keys
    }
  }
}
