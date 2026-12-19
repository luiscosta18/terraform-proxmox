<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.13.0 |
| <a name="requirement_proxmox"></a> [proxmox](#requirement\_proxmox) | ~> 0.126.0 |
| <a name="requirement_talos"></a> [talos](#requirement\_talos) | ~> 0.12.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_proxmox"></a> [proxmox](#provider\_proxmox) | ~> 0.126.0 |
| <a name="provider_talos"></a> [talos](#provider\_talos) | ~> 0.12.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [proxmox_download_file.talos_iso](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/download_file) | resource |
| [proxmox_virtual_environment_vm.controlplane](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/virtual_environment_vm) | resource |
| [proxmox_virtual_environment_vm.worker](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/virtual_environment_vm) | resource |
| [talos_cluster_kubeconfig.this](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/resources/cluster_kubeconfig) | resource |
| [talos_machine_bootstrap.this](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/resources/machine_bootstrap) | resource |
| [talos_machine_configuration_apply.controlplane](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/resources/machine_configuration_apply) | resource |
| [talos_machine_configuration_apply.worker](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/resources/machine_configuration_apply) | resource |
| [talos_machine_secrets.this](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/resources/machine_secrets) | resource |
| [talos_client_configuration.this](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/data-sources/client_configuration) | data source |
| [talos_cluster_health.controlplane](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/data-sources/cluster_health) | data source |
| [talos_machine_configuration.controlplane](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/data-sources/machine_configuration) | data source |
| [talos_machine_configuration.worker](https://registry.terraform.io/providers/siderolabs/talos/latest/docs/data-sources/machine_configuration) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cluster"></a> [cluster](#input\_cluster) | Talos/Kubernetes cluster configuration. | <pre>object({<br/>    name               = string<br/>    endpoint           = string<br/>    talos_version      = string<br/>    kubernetes_version = string<br/>    vip                = string<br/>  })</pre> | n/a | yes |
| <a name="input_controlplane_config_patches"></a> [controlplane\_config\_patches](#input\_controlplane\_config\_patches) | Talos configuration patches applied to control-plane nodes. | `list(string)` | `[]` | no |
| <a name="input_controlplanes"></a> [controlplanes](#input\_controlplanes) | Talos control-plane VM inventory. | <pre>map(object({<br/>    vmid      = optional(number)<br/>    node_name = string<br/><br/>    mac_address = optional(string)<br/><br/>    cores              = optional(number, 2)<br/>    memory             = optional(number, 4096)<br/>    disk_size          = optional(number, 32)<br/>    longhorn_disk_size = optional(number)<br/><br/>    cpu_type = optional(string, "host")<br/><br/>    labels = optional(map(string), {})<br/>  }))</pre> | n/a | yes |
| <a name="input_machine_config_patches"></a> [machine\_config\_patches](#input\_machine\_config\_patches) | Talos configuration patches applied to all nodes. | `list(string)` | `[]` | no |
| <a name="input_management_cidr"></a> [management\_cidr](#input\_management\_cidr) | IPv4 CIDR used by Talos management interfaces. | `string` | n/a | yes |
| <a name="input_proxmox"></a> [proxmox](#input\_proxmox) | Proxmox storage and network configuration. | <pre>object({<br/>    image_datastore = string<br/>    disk_datastore  = string<br/>    network_bridge  = string<br/>  })</pre> | n/a | yes |
| <a name="input_talos_image"></a> [talos\_image](#input\_talos\_image) | Talos installation image configuration. | <pre>object({<br/>    iso_url            = string<br/>    installer_url      = string<br/>    checksum           = string<br/>    checksum_algorithm = optional(string, "sha256")<br/>  })</pre> | n/a | yes |
| <a name="input_worker_config_patches"></a> [worker\_config\_patches](#input\_worker\_config\_patches) | Talos configuration patches applied to worker nodes. | `list(string)` | `[]` | no |
| <a name="input_workers"></a> [workers](#input\_workers) | Talos worker VM inventory. | <pre>map(object({<br/>    vmid      = optional(number)<br/>    node_name = string<br/><br/>    mac_address = optional(string)<br/><br/>    cores              = optional(number, 4)<br/>    memory             = optional(number, 8192)<br/>    disk_size          = optional(number, 64)<br/>    longhorn_disk_size = optional(number)<br/><br/>    cpu_type = optional(string, "host")<br/><br/>    labels = optional(map(string), {})<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bootstrap_controlplane"></a> [bootstrap\_controlplane](#output\_bootstrap\_controlplane) | Inventory key of the bootstrap control-plane node. |
| <a name="output_bootstrap_node"></a> [bootstrap\_node](#output\_bootstrap\_node) | Management IPv4 address of the bootstrap control-plane node. |
| <a name="output_cluster_endpoint"></a> [cluster\_endpoint](#output\_cluster\_endpoint) | Kubernetes API endpoint. |
| <a name="output_cluster_name"></a> [cluster\_name](#output\_cluster\_name) | Kubernetes cluster name. |
| <a name="output_cluster_vip"></a> [cluster\_vip](#output\_cluster\_vip) | Cluster virtual IP. |
| <a name="output_controlplane_all_ips"></a> [controlplane\_all\_ips](#output\_controlplane\_all\_ips) | All IPv4 addresses reported by Proxmox for control-plane nodes. |
| <a name="output_controlplane_ips"></a> [controlplane\_ips](#output\_controlplane\_ips) | Selected management IPv4 addresses of the Talos control-plane nodes. |
| <a name="output_controlplane_vmids"></a> [controlplane\_vmids](#output\_controlplane\_vmids) | Proxmox VM IDs of the control-plane nodes. |
| <a name="output_kubeconfig"></a> [kubeconfig](#output\_kubeconfig) | Kubernetes kubeconfig. |
| <a name="output_kubernetes_version"></a> [kubernetes\_version](#output\_kubernetes\_version) | Configured Kubernetes version. |
| <a name="output_node_ips"></a> [node\_ips](#output\_node\_ips) | Selected management IPv4 addresses of all Talos nodes. |
| <a name="output_talos_version"></a> [talos\_version](#output\_talos\_version) | Configured Talos version. |
| <a name="output_talosconfig"></a> [talosconfig](#output\_talosconfig) | Talos client configuration. |
| <a name="output_worker_all_ips"></a> [worker\_all\_ips](#output\_worker\_all\_ips) | All IPv4 addresses reported by Proxmox for worker nodes. |
| <a name="output_worker_ips"></a> [worker\_ips](#output\_worker\_ips) | Selected management IPv4 addresses of the Talos worker nodes. |
| <a name="output_worker_vmids"></a> [worker\_vmids](#output\_worker\_vmids) | Proxmox VM IDs of the worker nodes. |
<!-- END_TF_DOCS -->
