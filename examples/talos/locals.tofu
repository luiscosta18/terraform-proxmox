locals {
  #
  # ==========================================================================
  # Talos cluster
  # ==========================================================================
  #

  talos_cluster = {
    name               = "homelab"
    talos_version      = "v1.14.8"
    kubernetes_version = "1.38.0"

    #
    # Reserved Layer-2 VIP.
    #
    # Must NOT be inside the DHCP pool.
    #

    vip = var.talos_vip

    #
    # Stable Kubernetes/Talos API endpoint.
    #

    endpoint = "https://${var.talos_vip}:6443"
  }

  #
  # ==========================================================================
  # Proxmox
  # ==========================================================================
  #

  talos_proxmox = {
    image_datastore = "local"
    disk_datastore  = "local-lvm"
    network_bridge  = "vmbr0"
  }

  #
  # ==========================================================================
  # Talos Image Factory
  # ==========================================================================
  #

  talos_image = {
    iso_url = "https://factory.talos.dev/image/376567988ad370138ad8b2698212367b8edcb69b5fd68c80be1f2ec7d603b4ba/v1.14.8/metal-amd64.iso"

    installer_url = "factory.talos.dev/metal-installer/376567988ad370138ad8b2698212367b8edcb69b5fd68c80be1f2ec7d603b4ba:v1.14.8"

    checksum           = "b56657d1e5852ce4ba26347d2f6a9656cd432189f3fb5a21249ccdaf9b87cad8"
    checksum_algorithm = "sha256"
  }



  talos_machine_config_patches = [
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeFlannelCNIConfig"
      "$patch"   = "delete"
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeletConfig"
      extraArgs = {
        "rotate-server-certificates" = "true"
      }
    }),
  ]

  talos_controlplane_config_patches = [
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeProxyConfig"
      enabled    = false
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeTalosAPIAccessConfig"
      allowedRoles = [
        "os:etcd:backup",
      ]
      allowedKubernetesNamespaces = [
        "talos-backup",
      ]
    }),
  ]

  #
  # ==========================================================================
  # Node counts
  # ==========================================================================
  #

  talos_controlplane_count = 3
  talos_worker_count       = 2

  #
  # ==========================================================================
  # Control-plane defaults
  # ==========================================================================
  #

  talos_controlplane_defaults = {
    cores              = 4
    memory             = 8192
    disk_size          = 40
    longhorn_disk_size = 40
  }

  #
  # ==========================================================================
  # Worker defaults
  # ==========================================================================
  #

  talos_worker_defaults = {
    cores     = 4
    memory    = 8192
    disk_size = 40
  }

  #
  # ==========================================================================
  # Proxmox nodes
  # ==========================================================================
  #

  talos_proxmox_nodes = [
    "pve",
  ]

  #
  # ==========================================================================
  # Control-plane VMs
  # ==========================================================================
  #

  talos_controlplanes = {
    for index in range(local.talos_controlplane_count) :
    format("%02d", index + 1) => {
      node_name = local.talos_proxmox_nodes[
        index % length(local.talos_proxmox_nodes)
      ]

      cores              = local.talos_controlplane_defaults.cores
      memory             = local.talos_controlplane_defaults.memory
      disk_size          = local.talos_controlplane_defaults.disk_size
      longhorn_disk_size = local.talos_controlplane_defaults.longhorn_disk_size

      labels = {
        "node-role.kubernetes.io/control-plane" = ""
      }
    }
  }

  #
  # ==========================================================================
  # Worker VMs
  # ==========================================================================
  #

  talos_workers = {
    for index in range(local.talos_worker_count) :
    format("%02d", index + 1) => {
      node_name = local.talos_proxmox_nodes[
        index % length(local.talos_proxmox_nodes)
      ]

      cores     = local.talos_worker_defaults.cores
      memory    = local.talos_worker_defaults.memory
      disk_size = local.talos_worker_defaults.disk_size

      labels = {
        nodegroup = "general"
      }

      longhorn_disk_size = 40
    }
  }
}
