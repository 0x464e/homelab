resource "proxmox_virtual_environment_vm" "truenas" {
  node_name   = "pve"
  vm_id       = 100
  name        = "TrueNAS"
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
    dedicated = 24576
    floating  = 24576
  }

  startup {
    order    = 1
    up_delay = 90
  }

  network_device {
    bridge      = "vmbr0"
    model       = "virtio"
    mac_address = "BC:24:11:28:9D:DD"
  }

  disk {
    interface    = "scsi0"
    datastore_id = "local-zfs"
    file_format  = "raw"
    size         = 32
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

  hostpci {
    device  = "hostpci0"
    mapping = "LSI-HBA"
    pcie    = true
    rombar  = false
  }
}
