resource "proxmox_download_file" "debian_cloud" {
  node_name           = "pve"
  datastore_id        = "local"
  content_type        = "import"
  file_name           = "provisioning-debian-13-generic-amd64-20261130-2678.qcow2"
  url                 = "https://cloud.debian.org/images/cloud/trixie/20261130-2678/debian-13-generic-amd64-20261130-2678.qcow2"
  checksum_algorithm  = "sha512"
  checksum            = "34df5beb4e112480ee30c205083cc0890ca2b9f27471b15dcf183799c3c5a547ce0b5fa75fcf1447a353ba077a9da1fee2820ef147027a977c57ffc3f8fe7af0"
  overwrite           = false
  overwrite_unmanaged = false
  upload_timeout      = 1800
}
