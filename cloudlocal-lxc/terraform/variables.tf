# Settings that depend on your hardware and network. See terraform.tfvars.example.

variable "endpoint" {
  description = "URL of the Proxmox API, for example https://192.168.1.10:8006/."
  type        = string
}

variable "api_token" {
  description = "Token created by proxmox/01-prepare-host.sh."
  type        = string
  sensitive   = true
}

variable "insecure" {
  description = "Accept the self-signed certificate of Proxmox."
  type        = bool
  default     = true
}

variable "node_name" {
  description = "Name of the Proxmox node."
  type        = string
}

variable "template_id" {
  description = "Template built by proxmox/02-create-template.sh."
  type        = number
  default     = 9000
}

variable "storage" {
  description = "Proxmox storage that holds the VM disks."
  type        = string
  default     = "local-lvm"
}

variable "external_bridge" {
  description = "Bridge connected to your network."
  type        = string
  default     = "vmbr0"
}

variable "internal_bridge" {
  description = "Isolated bridge of the cloud."
  type        = string
  default     = "vmbr1"
}

variable "internal_prefix" {
  description = "First three bytes of the internal /24 network."
  type        = string
  default     = "192.168.47"
}

variable "router_external_address" {
  description = "Static address of the router on your network, with its prefix, for example 192.168.1.50/24."
  type        = string
}

variable "external_gateway" {
  description = "Gateway of your network."
  type        = string
}

variable "upstream_dns" {
  description = "DNS servers used by the router."
  type        = list(string)
  default     = ["9.9.9.9", "1.1.1.1"]
}

variable "ssh_public_key" {
  description = "Public key installed on every VM."
  type        = string
}

variable "admin_user" {
  description = "Account created on every VM, used by Ansible and by the developer."
  type        = string
  default     = "dev"
}

variable "nas_data_disk_gb" {
  description = "Size of the NAS data disk."
  type        = number
  default     = 100
}

variable "first_vm_id" {
  description = "VM IDs are this value plus the last byte of the address."
  type        = number
  default     = 1000
}

variable "ct_template_file_id" {
  description = "Container template printed by proxmox/02-download-ct-template.sh."
  type        = string
}
