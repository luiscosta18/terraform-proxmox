variable "proxmox_endpoint" {
  description = "Proxmox endpoint URL."
  type        = string
}

variable "proxmox_api_token" {
  description = "Proxmox API token."
  type        = string
  sensitive   = true
}

#
# ==========================================================================
# Talos network configuration
# ==========================================================================
#

variable "talos_vip" {
  description = "Reserved Layer-2 virtual IP for the Talos and Kubernetes API endpoints."
  type        = string
}

variable "management_cidr" {
  description = "IPv4 CIDR used for Talos node management address discovery."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.management_cidr))
    error_message = "management_cidr must be a valid IPv4 CIDR."
  }
}
