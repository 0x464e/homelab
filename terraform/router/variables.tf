variable "proxmox_api_endpoint" {
  type        = string
  description = "Router Proxmox HTTPS URL without the /api2/json suffix."
  default     = "https://192.168.10.3:8006/"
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

variable "container_ssh_public_keys" {
  type        = list(string)
  description = "Public SSH keys for root when provisioning router containers."

  validation {
    condition     = length(var.container_ssh_public_keys) > 0 && alltrue([for key in var.container_ssh_public_keys : trimspace(key) != ""])
    error_message = "Supply at least one non-empty SSH public key."
  }
}
