variable "proxmox_api_endpoint" {
  type        = string
  description = "Server Proxmox HTTPS URL without the /api2/json suffix."
  default     = "https://192.168.10.4:8006/"
}

variable "proxmox_api_token" {
  type        = string
  description = "Proxmox API token in the form user@realm!token-id=secret."
  sensitive   = true

  validation {
    condition     = can(regex("^[^[:space:]@]+@[^[:space:]!]+![^[:space:]=]+=[^[:space:]]+$", var.proxmox_api_token))
    error_message = "Set proxmox_api_token in terraform.tfvars to the full token in the form user@realm!token-id=secret."
  }
}

variable "ansible_ssh_public_keys" {
  type        = list(string)
  description = "Public SSH keys for the Docker VM's native cloud-init operator account (otto)."

  validation {
    condition     = length(var.ansible_ssh_public_keys) > 0 && alltrue([for key in var.ansible_ssh_public_keys : trimspace(key) != ""])
    error_message = "Supply at least one non-empty SSH public key."
  }
}
