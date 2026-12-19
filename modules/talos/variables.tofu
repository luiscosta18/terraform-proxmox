#
# ==========================================================================
# Control-plane inventory
# ==========================================================================
#

variable "controlplanes" {
  description = "Talos control-plane VM inventory."

  type = map(object({
    vmid      = optional(number)
    node_name = string

    mac_address = optional(string)

    cores              = optional(number, 2)
    memory             = optional(number, 4096)
    disk_size          = optional(number, 32)
    longhorn_disk_size = optional(number)

    cpu_type = optional(string, "host")

    labels = optional(map(string), {})
  }))

  validation {
    condition = (
      length(var.controlplanes) >= 3 &&
      alltrue([
        for node in values(var.controlplanes) :
        node.cores >= 1 &&
        node.cores == floor(node.cores) &&
        node.memory >= 2048 &&
        node.disk_size >= 20 &&
        (
          node.longhorn_disk_size == null ||
          node.longhorn_disk_size > 0
        ) &&
        (
          node.vmid == null ||
          (
            node.vmid >= 100 &&
            node.vmid <= 999999 &&
            node.vmid == floor(node.vmid)
          )
        ) &&
        length(trimspace(node.node_name)) > 0 &&
        length(trimspace(node.cpu_type)) > 0 &&
        (
          node.mac_address == null ||
          can(regex(
            "^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$",
            node.mac_address
          ))
        )
      ])
    )

    error_message = "At least 3 control-plane nodes are required. Nodes must have valid CPU, memory, disk, VM ID, Proxmox node name, CPU type and MAC address values."
  }

  validation {
    condition = (
      length(distinct([
        for node in values(var.controlplanes) :
        node.vmid
        if node.vmid != null
      ])) ==
      length([
        for node in values(var.controlplanes) :
        node.vmid
        if node.vmid != null
      ])
    )

    error_message = "Control-plane VM IDs must be unique."
  }

  validation {
    condition = (
      length(distinct([
        for node in values(var.controlplanes) :
        lower(node.mac_address)
        if node.mac_address != null
      ])) ==
      length([
        for node in values(var.controlplanes) :
        node.mac_address
        if node.mac_address != null
      ])
    )

    error_message = "Control-plane MAC addresses must be unique."
  }
}

#
# ==========================================================================
# Worker inventory
# ==========================================================================
#

variable "workers" {
  description = "Talos worker VM inventory."

  type = map(object({
    vmid      = optional(number)
    node_name = string

    mac_address = optional(string)

    cores              = optional(number, 4)
    memory             = optional(number, 8192)
    disk_size          = optional(number, 64)
    longhorn_disk_size = optional(number)

    cpu_type = optional(string, "host")

    labels = optional(map(string), {})
  }))

  default = {}

  validation {
    condition = alltrue([
      for node in values(var.workers) :
      node.cores >= 1 &&
      node.cores == floor(node.cores) &&
      node.memory >= 2048 &&
      node.disk_size >= 20 &&
      (
        node.longhorn_disk_size == null ||
        node.longhorn_disk_size > 0
      ) &&
      (
        node.vmid == null ||
        (
          node.vmid >= 100 &&
          node.vmid <= 999999 &&
          node.vmid == floor(node.vmid)
        )
      ) &&
      length(trimspace(node.node_name)) > 0 &&
      length(trimspace(node.cpu_type)) > 0 &&
      (
        node.mac_address == null ||
        can(regex(
          "^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$",
          node.mac_address
        ))
      )
    ])

    error_message = "Worker nodes must have valid CPU, memory, disk, VM ID, Proxmox node name, CPU type and MAC address values."
  }

  validation {
    condition = (
      length(distinct([
        for node in values(var.workers) :
        node.vmid
        if node.vmid != null
      ])) ==
      length([
        for node in values(var.workers) :
        node.vmid
        if node.vmid != null
      ])
    )

    error_message = "Worker VM IDs must be unique."
  }

  validation {
    condition = (
      length(distinct([
        for node in values(var.workers) :
        lower(node.mac_address)
        if node.mac_address != null
      ])) ==
      length([
        for node in values(var.workers) :
        node.mac_address
        if node.mac_address != null
      ])
    )

    error_message = "Worker MAC addresses must be unique."
  }
}

#
# ==========================================================================
# Cluster configuration
# ==========================================================================
#

variable "cluster" {
  description = "Talos/Kubernetes cluster configuration."

  type = object({
    name               = string
    endpoint           = string
    talos_version      = string
    kubernetes_version = string
    vip                = string
  })

  validation {
    condition = (
      length(trimspace(var.cluster.name)) > 0 &&
      startswith(var.cluster.endpoint, "https://") &&
      can(cidrnetmask("${var.cluster.vip}/32")) &&
      length(trimspace(var.cluster.talos_version)) > 0 &&
      length(trimspace(var.cluster.kubernetes_version)) > 0
    )

    error_message = "Cluster name and versions must not be empty, endpoint must use HTTPS, and VIP must be a valid IPv4 address."
  }
}

#
# ==========================================================================
# Management network
# ==========================================================================
#

variable "management_cidr" {
  description = "IPv4 CIDR used by Talos management interfaces."

  type = string

  validation {
    condition = can(
      cidrnetmask(var.management_cidr)
    )

    error_message = "management_cidr must be a valid IPv4 CIDR."
  }
}

#
# ==========================================================================
# Proxmox configuration
# ==========================================================================
#

variable "proxmox" {
  description = "Proxmox storage and network configuration."

  type = object({
    image_datastore = string
    disk_datastore  = string
    network_bridge  = string
  })

  validation {
    condition = alltrue([
      for value in [
        var.proxmox.image_datastore,
        var.proxmox.disk_datastore,
        var.proxmox.network_bridge,
      ] :
      length(trimspace(value)) > 0
    ])

    error_message = "Proxmox datastore and network bridge values must not be empty."
  }
}

#
# ==========================================================================
# Talos image configuration
# ==========================================================================
#

variable "talos_image" {
  description = "Talos installation image configuration."

  type = object({
    iso_url            = string
    installer_url      = string
    checksum           = string
    checksum_algorithm = optional(string, "sha256")
  })

  validation {
    condition = (
      length(trimspace(var.talos_image.iso_url)) > 0 &&
      length(trimspace(var.talos_image.installer_url)) > 0 &&
      lower(var.talos_image.checksum_algorithm) == "sha256" &&
      can(regex(
        "^[a-fA-F0-9]{64}$",
        var.talos_image.checksum
      ))
    )

    error_message = "Talos image URLs must not be empty and checksum must be a valid SHA256 hash."
  }
}

#
# ==========================================================================
# Common machine configuration patches
# ==========================================================================
#

variable "machine_config_patches" {
  description = "Talos configuration patches applied to all nodes."

  type    = list(string)
  default = []
}

#
# ==========================================================================
# Control-plane configuration patches
# ==========================================================================
#

variable "controlplane_config_patches" {
  description = "Talos configuration patches applied to control-plane nodes."

  type    = list(string)
  default = []
}

#
# ==========================================================================
# Worker configuration patches
# ==========================================================================
#

variable "worker_config_patches" {
  description = "Talos configuration patches applied to worker nodes."

  type    = list(string)
  default = []
}
