#
# ==========================================================================
# Locals
# ==========================================================================
#

locals {
  #
  # Talos installation configuration.
  #

  talos_install_config_patch = yamlencode({
    apiVersion = "v1alpha1"
    kind       = "UnattendedInstallConfig"

    installer = {
      image = var.talos_image.installer_url
    }

    provisioning = {
      diskSelector = {
        match = "disk.dev_path == \"/dev/sda\""
      }

      wipe = false
    }
  })

  #
  # Management IP discovery.
  #
  # Select the first IPv4 address belonging to the configured
  # management network.
  #
  # Excludes:
  # - Loopback
  # - Link-local
  # - Cluster VIP
  #

  controlplane_ips = {
    for name, vm in proxmox_virtual_environment_vm.controlplane :
    name => try(
      [
        for ip in flatten(vm.ipv4_addresses) :
        ip
        if can(cidrhost("${ip}/32", 0))
        && cidrcontains(var.management_cidr, ip)
        && ip != var.cluster.vip
      ][0],
      null
    )
  }

  worker_ips = {
    for name, vm in proxmox_virtual_environment_vm.worker :
    name => try(
      [
        for ip in flatten(vm.ipv4_addresses) :
        ip
        if can(cidrhost("${ip}/32", 0))
        && cidrcontains(var.management_cidr, ip)
        && ip != var.cluster.vip
      ][0],
      null
    )
  }

  #
  # All discovered node IPs.
  #
  # compact() prevents null values from being passed to Talos.
  #

  all_ips = compact(concat(
    values(local.controlplane_ips),
    values(local.worker_ips),
  ))

  #
  # Deterministic bootstrap node.
  #

  bootstrap_controlplane = sort(keys(var.controlplanes))[0]

  bootstrap_node = local.controlplane_ips[
    local.bootstrap_controlplane
  ]

  #
  # Control-plane addresses.
  #

  controlplane_node_ips = compact([
    for name in sort(keys(var.controlplanes)) :
    local.controlplane_ips[name]
  ])

  #
  # Proxmox nodes used by the cluster.
  #

  proxmox_nodes = toset(concat(
    [
      for node in values(var.controlplanes) :
      node.node_name
    ],
    [
      for node in values(var.workers) :
      node.node_name
    ],
  ))
}

#
# ==========================================================================
# Talos machine secrets
# ==========================================================================
#

resource "talos_machine_secrets" "this" {
  talos_version = var.cluster.talos_version

  lifecycle {
    # Preserve cluster identity during Talos upgrades.
    ignore_changes = [
      talos_version
    ]
  }
}

#
# ==========================================================================
# Talos ISO
# ==========================================================================
#

resource "proxmox_download_file" "talos_iso" {
  for_each = local.proxmox_nodes

  content_type = "iso"

  node_name    = each.key
  datastore_id = var.proxmox.image_datastore

  url = var.talos_image.iso_url

  checksum           = var.talos_image.checksum
  checksum_algorithm = var.talos_image.checksum_algorithm

  file_name = "talos-${var.cluster.talos_version}-amd64.iso"

  overwrite = true

  lifecycle {
    create_before_destroy = true
  }
}

#
# ==========================================================================
# Control-plane VMs
# ==========================================================================
#

resource "proxmox_virtual_environment_vm" "controlplane" {
  for_each = var.controlplanes

  name      = "${var.cluster.name}-controlplane-${each.key}"
  node_name = each.value.node_name
  vm_id     = each.value.vmid

  description = "Talos control-plane node ${each.key}"

  machine = "q35"
  bios    = "ovmf"

  started         = true
  stop_on_destroy = true
  on_boot         = true

  cpu {
    cores   = each.value.cores
    sockets = 1
    type    = each.value.cpu_type
  }

  memory {
    dedicated = each.value.memory
    floating  = each.value.memory
  }

  efi_disk {
    datastore_id      = var.proxmox.disk_datastore
    type              = "4m"
    pre_enrolled_keys = false
  }

  scsi_hardware = "virtio-scsi-pci"

  disk {
    datastore_id = var.proxmox.disk_datastore
    interface    = "scsi0"
    size         = each.value.disk_size
    discard      = "on"
  }

  dynamic "disk" {
    for_each = each.value.longhorn_disk_size == null ? [] : [
      each.value.longhorn_disk_size
    ]

    content {
      datastore_id = var.proxmox.disk_datastore
      interface    = "scsi1"
      size         = disk.value
      discard      = "on"
      ssd          = true
    }
  }

  cdrom {
    interface = "ide2"

    file_id = proxmox_download_file.talos_iso[
      each.value.node_name
    ].id
  }

  boot_order = [
    "scsi0",
    "ide2",
  ]

  agent {
    enabled = true

    wait_for_ip {
      disabled = false
      ipv4     = true
      ipv6     = false
    }
  }

  network_device {
    bridge      = var.proxmox.network_bridge
    model       = "virtio"
    mac_address = each.value.mac_address
  }

  operating_system {
    type = "l26"
  }

  tags = [
    "cluster-${var.cluster.name}",
    "os-talos",
    "role-controlplane",
  ]

  lifecycle {
    ignore_changes = [
      efi_disk[0].pre_enrolled_keys
    ]
  }
}

#
# ==========================================================================
# Worker VMs
# ==========================================================================
#

resource "proxmox_virtual_environment_vm" "worker" {
  for_each = var.workers

  name      = "${var.cluster.name}-worker-${each.key}"
  node_name = each.value.node_name
  vm_id     = each.value.vmid

  description = "Talos worker node ${each.key}"

  machine = "q35"
  bios    = "ovmf"

  started         = true
  stop_on_destroy = true
  on_boot         = true

  cpu {
    cores   = each.value.cores
    sockets = 1
    type    = each.value.cpu_type
  }

  memory {
    dedicated = each.value.memory
    floating  = each.value.memory
  }

  efi_disk {
    datastore_id      = var.proxmox.disk_datastore
    type              = "4m"
    pre_enrolled_keys = false
  }

  scsi_hardware = "virtio-scsi-pci"

  disk {
    datastore_id = var.proxmox.disk_datastore
    interface    = "scsi0"
    size         = each.value.disk_size
    discard      = "on"
  }

  dynamic "disk" {
    for_each = each.value.longhorn_disk_size == null ? [] : [
      each.value.longhorn_disk_size
    ]

    content {
      datastore_id = var.proxmox.disk_datastore
      interface    = "scsi1"
      size         = disk.value
      discard      = "on"
      ssd          = true
    }
  }

  cdrom {
    interface = "ide2"

    file_id = proxmox_download_file.talos_iso[
      each.value.node_name
    ].id
  }

  boot_order = [
    "scsi0",
    "ide2",
  ]

  agent {
    enabled = true

    wait_for_ip {
      disabled = false
      ipv4     = true
      ipv6     = false
    }
  }

  network_device {
    bridge      = var.proxmox.network_bridge
    model       = "virtio"
    mac_address = each.value.mac_address
  }

  operating_system {
    type = "l26"
  }

  tags = [
    "cluster-${var.cluster.name}",
    "os-talos",
    "role-worker",
  ]

  lifecycle {
    ignore_changes = [
      efi_disk[0].pre_enrolled_keys
    ]
  }
}

#
# ==========================================================================
# Control-plane machine configuration
# ==========================================================================
#

data "talos_machine_configuration" "controlplane" {
  for_each = var.controlplanes

  cluster_name       = var.cluster.name
  cluster_endpoint   = var.cluster.endpoint
  machine_type       = "controlplane"
  talos_version      = var.cluster.talos_version
  kubernetes_version = var.cluster.kubernetes_version

  machine_secrets = talos_machine_secrets.this.machine_secrets

  config_patches = concat(
    var.machine_config_patches,
    var.controlplane_config_patches,

    [
      yamlencode({
        machine = {
          network = {
            interfaces = [
              {
                deviceSelector = {
                  physical = true
                }

                dhcp = true

                vip = {
                  ip = var.cluster.vip
                }
              }
            ]
          }
        }
      }),

      local.talos_install_config_patch,

      yamlencode({
        apiVersion = "v1alpha1"
        kind       = "KubeNodeConfig"
        labels     = each.value.labels
      }),
    ],

    each.value.longhorn_disk_size == null ? [] : [
      yamlencode({
        apiVersion = "v1alpha1"
        kind       = "UserVolumeConfig"
        name       = "longhorn"

        provisioning = {
          diskSelector = {
            match = "disk.dev_path == \"/dev/sdb\""
          }

          grow    = false
          maxSize = "${each.value.longhorn_disk_size}GB"
        }
      })
    ]
  )
}

#
# ==========================================================================
# Worker machine configuration
# ==========================================================================
#

data "talos_machine_configuration" "worker" {
  for_each = var.workers

  cluster_name       = var.cluster.name
  cluster_endpoint   = var.cluster.endpoint
  machine_type       = "worker"
  talos_version      = var.cluster.talos_version
  kubernetes_version = var.cluster.kubernetes_version

  machine_secrets = talos_machine_secrets.this.machine_secrets

  config_patches = concat(
    var.machine_config_patches,
    var.worker_config_patches,

    [
      yamlencode({
        machine = {
          network = {
            interfaces = [
              {
                deviceSelector = {
                  physical = true
                }

                dhcp = true
              }
            ]
          }
        }
      }),

      local.talos_install_config_patch,

      yamlencode({
        apiVersion = "v1alpha1"
        kind       = "KubeNodeConfig"
        labels     = each.value.labels
      }),
    ],

    each.value.longhorn_disk_size == null ? [] : [
      yamlencode({
        apiVersion = "v1alpha1"
        kind       = "UserVolumeConfig"
        name       = "longhorn"

        provisioning = {
          diskSelector = {
            match = "disk.dev_path == \"/dev/sdb\""
          }

          grow    = false
          maxSize = "${each.value.longhorn_disk_size}GB"
        }
      })
    ]
  )
}

#
# ==========================================================================
# Apply control-plane configuration
# ==========================================================================
#

resource "talos_machine_configuration_apply" "controlplane" {
  for_each = var.controlplanes

  node     = local.controlplane_ips[each.key]
  endpoint = local.controlplane_ips[each.key]

  client_configuration = (
    talos_machine_secrets.this.client_configuration
  )

  machine_configuration_input = (
    data.talos_machine_configuration.controlplane[
      each.key
    ].machine_configuration
  )

  apply_mode = "auto"

  depends_on = [
    proxmox_virtual_environment_vm.controlplane,
  ]

  lifecycle {
    precondition {
      condition = (
        local.controlplane_ips[each.key] != null
      )

      error_message = "Unable to discover a control-plane IPv4 address in management_cidr for ${each.key}."
    }
  }
}

#
# ==========================================================================
# Bootstrap
# ==========================================================================
#

resource "talos_machine_bootstrap" "this" {
  node     = local.bootstrap_node
  endpoint = local.bootstrap_node

  client_configuration = (
    talos_machine_secrets.this.client_configuration
  )

  depends_on = [
    talos_machine_configuration_apply.controlplane,
  ]

  lifecycle {
    precondition {
      condition = (
        local.bootstrap_node != null
      )

      error_message = "Unable to discover the bootstrap control-plane IP address."
    }
  }
}

#
# ==========================================================================
# Control-plane health
# ==========================================================================
#

data "talos_cluster_health" "controlplane" {
  client_configuration = (
    talos_machine_secrets.this.client_configuration
  )

  control_plane_nodes = local.controlplane_node_ips

  endpoints = [
    local.bootstrap_node
  ]

  depends_on = [
    talos_machine_bootstrap.this,
  ]
}

#
# ==========================================================================
# Apply worker configuration
# ==========================================================================
#

resource "talos_machine_configuration_apply" "worker" {
  for_each = var.workers

  node     = local.worker_ips[each.key]
  endpoint = local.worker_ips[each.key]

  client_configuration = (
    talos_machine_secrets.this.client_configuration
  )

  machine_configuration_input = (
    data.talos_machine_configuration.worker[
      each.key
    ].machine_configuration
  )

  apply_mode = "auto"

  depends_on = [
    data.talos_cluster_health.controlplane,
    proxmox_virtual_environment_vm.worker,
  ]

  lifecycle {
    precondition {
      condition = (
        local.worker_ips[each.key] != null
      )

      error_message = "Unable to discover a worker IPv4 address in management_cidr for ${each.key}."
    }
  }
}

#
# ==========================================================================
# Talos client configuration
# ==========================================================================
#

data "talos_client_configuration" "this" {
  cluster_name = var.cluster.name

  client_configuration = (
    talos_machine_secrets.this.client_configuration
  )

  nodes = local.all_ips

  #
  # Talos API endpoints are addresses, not HTTPS URLs.
  #

  endpoints = [
    var.cluster.vip
  ]

  depends_on = [
    data.talos_cluster_health.controlplane,
  ]
}

#
# ==========================================================================
# Kubernetes kubeconfig
# ==========================================================================
#

resource "talos_cluster_kubeconfig" "this" {
  node = local.bootstrap_node

  endpoint = local.bootstrap_node

  client_configuration = (
    talos_machine_secrets.this.client_configuration
  )

  depends_on = [
    data.talos_cluster_health.controlplane,
  ]
}
