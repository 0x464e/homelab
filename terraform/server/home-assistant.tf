resource "proxmox_virtual_environment_vm" "home_assistant" {
  node_name   = "pve"
  vm_id       = 102
  name        = "Home-Assistant"
  description = "Managed by Terraform."

  bios                = "ovmf"
  machine             = "q35"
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
    type = "l26"
  }

  agent {
    enabled = true
  }

  cpu {
    cores   = 2
    sockets = 1
    type    = "host"
    numa    = false
  }

  memory {
    dedicated = 4096
    floating  = 4096
  }

  startup {
    order = 3
  }

  network_device {
    bridge      = "vmbr0"
    model       = "virtio"
    mac_address = "BC:24:11:C6:63:E6"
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

  serial_device {
    device = "socket"
  }
}
