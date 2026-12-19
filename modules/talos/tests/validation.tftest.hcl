# ==========================================================================
# Mock providers
# ==========================================================================

mock_provider "proxmox" {}

mock_provider "talos" {}

# ==========================================================================
# Valid configuration
# ==========================================================================

run "valid_configuration" {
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

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp01"]

    values = {
      ipv4_addresses = [["192.168.1.11"]]
    }
  }

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp02"]

    values = {
      ipv4_addresses = [["192.168.1.12"]]
    }
  }

  override_resource {
    target = proxmox_virtual_environment_vm.controlplane["cp03"]

    values = {
      ipv4_addresses = [["192.168.1.13"]]
    }
  }

  override_resource {
    target = proxmox_virtual_environment_vm.worker["worker01"]

    values = {
      ipv4_addresses = [["192.168.1.20"]]
    }
  }

  assert {
    condition     = length(var.controlplanes) == 3
    error_message = "Expected three control-plane nodes."
  }

  assert {
    condition     = length(var.workers) == 1
    error_message = "Expected one worker node."
  }

  assert {
    condition     = local.controlplane_ips["cp01"] == "192.168.1.11"
    error_message = "Unexpected cp01 management IP."
  }

  assert {
    condition     = local.controlplane_ips["cp02"] == "192.168.1.12"
    error_message = "Unexpected cp02 management IP."
  }

  assert {
    condition     = local.controlplane_ips["cp03"] == "192.168.1.13"
    error_message = "Unexpected cp03 management IP."
  }

  assert {
    condition     = local.worker_ips["worker01"] == "192.168.1.20"
    error_message = "Unexpected worker01 management IP."
  }
}

# ==========================================================================
# Insufficient control planes
# ==========================================================================

run "reject_insufficient_controlplanes" {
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
    }
  }

  expect_failures = [
    var.controlplanes
  ]
}

# ==========================================================================
# Invalid management CIDR
# ==========================================================================

run "reject_invalid_management_cidr" {
  command = plan

  variables {
    management_cidr = "invalid-cidr"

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
  }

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

  expect_failures = [
    var.management_cidr
  ]
}

# ==========================================================================
# Invalid cluster VIP
# ==========================================================================

run "reject_invalid_cluster_vip" {
  command = plan

  variables {
    management_cidr = "192.168.1.0/24"

    cluster = {
      name               = "test"
      endpoint           = "https://192.168.1.10:6443"
      vip                = "invalid-ip"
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
  }

  expect_failures = [
    var.cluster
  ]
}

# ==========================================================================
# Invalid control-plane resources
# ==========================================================================

run "reject_invalid_controlplane_resources" {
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
        cores     = 0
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
  }

  expect_failures = [
    var.controlplanes
  ]
}

# ==========================================================================
# Invalid image checksum
# ==========================================================================

run "reject_invalid_image_checksum" {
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
      checksum           = "invalid"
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
  }

  expect_failures = [
    var.talos_image
  ]
}
