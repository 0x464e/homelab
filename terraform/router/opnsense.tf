resource "proxmox_virtual_environment_vm" "opnsense" {
  node_name   = "topton"
  vm_id       = 100
  name        = "OPNsense"
  description = "Managed by Terraform."

  bios                = "ovmf"
  scsi_hardware       = "virtio-scsi-pci"
  boot_order          = ["scsi0"]
  started             = true
  on_boot             = true
  protection          = true
  reboot_after_update = true

  lifecycle {
    prevent_destroy = true
  }

  operating_system {
    type = "other"
  }

  agent {
    enabled = true
  }

  cpu {
    cores   = 4
    sockets = 1
    type    = "host"
    numa    = false
  }

  memory {
    dedicated = 8192
    floating  = 8192
  }

  startup {
    order    = 1
    up_delay = 30
  }

  # WAN
  network_device {
    bridge      = "vmbr0"
    model       = "virtio"
    mac_address = "BC:24:11:9E:81:6A"
  }

  # Access point and VLAN trunk
  network_device {
    bridge      = "vmbr1"
    model       = "virtio"
    mac_address = "BC:24:11:7A:5A:FB"
  }

  # Main server
  network_device {
    bridge      = "vmbr2"
    model       = "virtio"
    mac_address = "BC:24:11:47:47:B3"
  }

  # Desktop PC
  network_device {
    bridge      = "vmbr3"
    model       = "virtio"
    mac_address = "BC:24:11:47:B9:3A"
  }

  disk {
    interface    = "scsi0"
    datastore_id = "local-zfs"
    file_format  = "raw"
    size         = 64
    cache        = "none"
    discard      = "on"
    ssd          = true
    replicate    = false
  }

  efi_disk {
    datastore_id      = "local-zfs"
    type              = "4m"
    pre_enrolled_keys = false
  }

  cdrom {
    interface = "ide2"
    file_id   = "none"
  }
}
