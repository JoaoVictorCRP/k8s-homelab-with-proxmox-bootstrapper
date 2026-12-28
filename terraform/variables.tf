variable "proxmox_endpoint" {
  description = "Proxmox API URL, e.g. https://192.168.1.10:8006/"
  type        = string
}

variable "proxmox_api_token" {
  description = "API token in the format user@realm!tokenid=secret"
  type        = string
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Skip TLS verification (Proxmox ships with a self-signed certificate)"
  type        = bool
  default     = true
}

variable "proxmox_ssh_username" {
  description = "SSH user on the Proxmox host, used to upload cloud-init snippets"
  type        = string
  default     = "root"
}

variable "proxmox_node" {
  description = "Proxmox node name, as shown in the web UI tree"
  type        = string
  default     = "pve"
}

variable "vm_datastore" {
  description = "Storage for the VM disks (local-lvm, local-zfs...)"
  type        = string
  default     = "local-lvm"
}

variable "snippets_datastore" {
  description = "Storage with the 'snippets' and 'iso' content types enabled"
  type        = string
  default     = "local"
}

variable "bridge" {
  description = "Proxmox network bridge for the VMs"
  type        = string
  default     = "vmbr0"
}

variable "gateway" {
  description = "Default gateway of the VM network"
  type        = string
}

variable "network_prefix" {
  description = "Prefix length of the VM network"
  type        = number
  default     = 24
}

variable "dns_servers" {
  description = "DNS servers for the VMs"
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

variable "domain" {
  description = "Domain used to build each VM's FQDN"
  type        = string
  default     = "homelab.lan"
}

variable "timezone" {
  description = "Timezone of the VMs, e.g. America/Sao_Paulo"
  type        = string
  default     = "Etc/UTC"
}

variable "ssh_public_key" {
  description = "SSH public key authorized for the VM user"
  type        = string
}

variable "vm_user" {
  description = "User created on the VMs, also used by Ansible"
  type        = string
  default     = "ubuntu"
}

variable "nodes" {
  description = "Cluster nodes (see terraform.tfvars.example)"
  type = map(object({
    vm_id  = number
    role   = string # control-plane | worker
    ip     = string
    cores  = number
    memory = number # MB
    disk   = number # GB
  }))

  validation {
    condition     = alltrue([for n in values(var.nodes) : contains(["control-plane", "worker"], n.role)])
    error_message = "Each node role must be \"control-plane\" or \"worker\"."
  }

  validation {
    condition     = length([for n in values(var.nodes) : n if n.role == "control-plane"]) == 1
    error_message = "Exactly one control-plane node is supported."
  }
}
