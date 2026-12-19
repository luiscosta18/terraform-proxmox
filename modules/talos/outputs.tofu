#
# ==========================================================================
# Control-plane IPs
# ==========================================================================
#

output "controlplane_ips" {
  description = "Selected management IPv4 addresses of the Talos control-plane nodes."

  value = local.controlplane_ips
}

output "controlplane_all_ips" {
  description = "All IPv4 addresses reported by Proxmox for control-plane nodes."

  value = {
    for name, vm in proxmox_virtual_environment_vm.controlplane :
    name => vm.ipv4_addresses
  }
}

#
# ==========================================================================
# Worker IPs
# ==========================================================================
#

output "worker_ips" {
  description = "Selected management IPv4 addresses of the Talos worker nodes."

  value = local.worker_ips
}

output "worker_all_ips" {
  description = "All IPv4 addresses reported by Proxmox for worker nodes."

  value = {
    for name, vm in proxmox_virtual_environment_vm.worker :
    name => vm.ipv4_addresses
  }
}

#
# ==========================================================================
# All node IPs
# ==========================================================================
#

output "node_ips" {
  description = "Selected management IPv4 addresses of all Talos nodes."

  value = local.all_ips
}

#
# ==========================================================================
# Bootstrap node
# ==========================================================================
#

output "bootstrap_node" {
  description = "Management IPv4 address of the bootstrap control-plane node."

  value = local.bootstrap_node
}

output "bootstrap_controlplane" {
  description = "Inventory key of the bootstrap control-plane node."

  value = local.bootstrap_controlplane
}

#
# ==========================================================================
# VM IDs
# ==========================================================================
#

output "controlplane_vmids" {
  description = "Proxmox VM IDs of the control-plane nodes."

  value = {
    for name, vm in proxmox_virtual_environment_vm.controlplane :
    name => vm.vm_id
  }
}

output "worker_vmids" {
  description = "Proxmox VM IDs of the worker nodes."

  value = {
    for name, vm in proxmox_virtual_environment_vm.worker :
    name => vm.vm_id
  }
}

#
# ==========================================================================
# Talos client configuration
# ==========================================================================
#

output "talosconfig" {
  description = "Talos client configuration."

  value     = data.talos_client_configuration.this.talos_config
  sensitive = true
}

#
# ==========================================================================
# Kubernetes kubeconfig
# ==========================================================================
#

output "kubeconfig" {
  description = "Kubernetes kubeconfig."

  value     = talos_cluster_kubeconfig.this.kubeconfig_raw
  sensitive = true
}

#
# ==========================================================================
# Cluster information
# ==========================================================================
#

output "cluster_name" {
  description = "Kubernetes cluster name."

  value = var.cluster.name
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint."

  value = var.cluster.endpoint
}

output "cluster_vip" {
  description = "Cluster virtual IP."

  value = var.cluster.vip
}

output "talos_version" {
  description = "Configured Talos version."

  value = var.cluster.talos_version
}

output "kubernetes_version" {
  description = "Configured Kubernetes version."

  value = var.cluster.kubernetes_version
}
