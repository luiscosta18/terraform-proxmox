#
# ==========================================================================
# Mock providers
# ==========================================================================
#

mock_provider "proxmox" {}

mock_provider "talos" {}

#
# ==========================================================================
# Management IP selection
# ==========================================================================
#

run "management_ip_selection" {
  command = plan

  variables {
    management_cidr = "192.168.1.0/24"

    cluster = {
      name               = "test"
      endpoint           = "https://192.168.1.10:6443"
      vip                = "192.168.1.10"
      talos_version      = "v1.14.0"
      kubernetes_version = "v1.38.0"
    }

    proxmox = {
      image_datastore = "local"
      disk_datastore  = "local-lvm"
      network_bridge  = "vmbr0"
    }

    talos_image = {
      iso_url            = "https://example.com/talos.iso"
      installer_url      = "factory.talos.dev/installer/test"
      checksum           = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
      checksum_algorithm = "sha256"
    }

    controlplanes = {
      cp01 = {
        vmid      = 100
        node_name = "pve01"
      }

      cp02 = {
        vmid      = 101
        node_name = "pve02"
      }

      cp03 = {
        vmid      = 102
        node_name = "pve03"
      }
    }

    workers = {
      worker01 = {
        vmid      = 200
        node_name = "pve01"
      }
    }
  }

  #
  # Mock ISO downloads.
  #

  override_resource {
    target = proxmox_download_file.talos_iso["pve01"]

    values = {
      id = "local:iso/talos-test.iso"
    }
  }

  override_resource {
    target = proxmox_download_file.talos_iso["pve02"]

    values = {
      id = "local:iso/talos-test.iso"
    }
  }

  override_resource {
    target = proxmox_download_file.talos_iso["pve03"]

    values = {
      id = "local:iso/talos-test.iso"
    }
  }

  #
  # Mock control-plane IP addresses.
  #

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp01"]

    values = {
      ipv4_addresses = [
        ["10.0.0.10"],
        ["192.168.1.11"],
      ]
    }
  }

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp02"]

    values = {
      ipv4_addresses = [
        ["192.168.1.12"],
        ["192.168.1.10"],
      ]
    }
  }

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp03"]

    values = {
      ipv4_addresses = [
        ["169.254.1.10"],
        ["192.168.1.13"],
      ]
    }
  }

  #
  # Mock worker IP addresses.
  #

  override_resource {
    target = proxmox_virtual_environment_vm.worker["worker01"]

    values = {
      ipv4_addresses = [
        ["192.168.1.20"],
        ["10.0.0.20"],
      ]
    }
  }

  #
  # Assertions.
  #

  assert {
    condition     = local.controlplane_ips["cp01"] == "192.168.1.11"
    error_message = "Control-plane cp01 must select its management network address."
  }

  assert {
    condition     = local.controlplane_ips["cp02"] == "192.168.1.12"
    error_message = "Control-plane cp02 must exclude the cluster VIP."
  }

  assert {
    condition     = local.controlplane_ips["cp03"] == "192.168.1.13"
    error_message = "Control-plane cp03 must exclude link-local addresses."
  }

  assert {
    condition     = local.worker_ips["worker01"] == "192.168.1.20"
    error_message = "Worker must select its management network address."
  }

  assert {
    condition     = length(local.all_ips) == 4
    error_message = "Expected four discovered management IP addresses."
  }

  assert {
    condition     = !contains(local.all_ips, var.cluster.vip)
    error_message = "The cluster VIP must not appear in the node IP list."
  }
}

#
# ==========================================================================
# Deterministic bootstrap selection
# ==========================================================================
#

run "deterministic_bootstrap_selection" {
  command = plan

  variables {
    management_cidr = "10.10.0.0/24"

    cluster = {
      name               = "test"
      endpoint           = "https://10.10.0.10:6443"
      vip                = "10.10.0.10"
      talos_version      = "v1.14.0"
      kubernetes_version = "v1.38.0"
    }

    proxmox = {
      image_datastore = "local"
      disk_datastore  = "local-lvm"
      network_bridge  = "vmbr0"
    }

    talos_image = {
      iso_url            = "https://example.com/talos.iso"
      installer_url      = "factory.talos.dev/installer/test"
      checksum           = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
      checksum_algorithm = "sha256"
    }

    controlplanes = {
      cp03 = {
        vmid      = 103
        node_name = "pve03"
      }

      cp01 = {
        vmid      = 101
        node_name = "pve01"
      }

      cp02 = {
        vmid      = 102
        node_name = "pve02"
      }
    }
  }

  #
  # Mock ISO downloads.
  #

  override_resource {
    target = proxmox_download_file.talos_iso["pve01"]

    values = {
      id = "local:iso/talos-test.iso"
    }
  }

  override_resource {
    target = proxmox_download_file.talos_iso["pve02"]

    values = {
      id = "local:iso/talos-test.iso"
    }
  }

  override_resource {
    target = proxmox_download_file.talos_iso["pve03"]

    values = {
      id = "local:iso/talos-test.iso"
    }
  }

  #
  # Mock control-plane IP addresses.
  #

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp01"]

    values = {
      ipv4_addresses = [
        ["10.10.0.11"]
      ]
    }
  }

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp02"]

    values = {
      ipv4_addresses = [
        ["10.10.0.12"]
      ]
    }
  }

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp03"]

    values = {
      ipv4_addresses = [
        ["10.10.0.13"]
      ]
    }
  }

  #
  # Assertions.
  #

  assert {
    condition     = local.bootstrap_controlplane == "cp01"
    error_message = "Bootstrap selection must use the lexicographically first control-plane key."
  }

  assert {
    condition     = local.bootstrap_node == "10.10.0.11"
    error_message = "Bootstrap must use the real control-plane management IP."
  }

  assert {
    condition     = !contains(local.all_ips, var.cluster.vip)
    error_message = "Bootstrap VIP must not be included in node IPs."
  }
}
