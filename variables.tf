variable "domain" {
  description = "The base domain for the hosts"
  type        = string
  default     = "sto.gentoomaniac.net"
}

variable "approle_token_ttl" {
  description = "TTL and max TTL of AppRole tokens in seconds; a token is used for one Puppet run"
  type        = number
  default     = 1800
}

variable "pve_node" {
  description = "The default Proxmox node"
  type        = string
  default     = "sto-proxmox-a1"
}

variable "hosts" {
  description = "Map of all hosts and their configurations"
  type = map(object({
    roles          = optional(list(string))
    extra_policies = optional(list(string), [])
    # Domain of the FQDN (role and policy names), when it isn't var.domain
    domain = optional(string)
    # Generate an AppRole secret ID in Terraform; always done for Proxmox VMs
    secret_id = optional(bool, false)
    proxmox = optional(object({
      vm_id         = number
      memory        = number
      on_boot       = bool
      startup_order = number
      cpu = optional(object({
        cores = number
        type  = optional(string, "qemu64")
      }))
      # Puppet installs qemu-guest-agent on every VM. The provider waits up to timeout for the
      # agent to report the VM's IPs, so keep it short: a VM without an answering agent then
      # stalls plan and apply for 30s instead of 15m.
      agent = optional(object({
        enabled = optional(bool, true)
        timeout = optional(string, "30s")
        trim    = optional(bool, true)
      }), {})
      # All disks of the VM, sorted by interface name as strings (scsi10 before scsi2).
      # Defaults match the provider, except file_format (its qcow2 fails on ZFS).
      disks = list(object({
        interface    = string                  # e.g. "scsi0"
        datastore_id = string                  # changing it moves the disk
        size         = number                  # in GB, can only grow
        file_format  = optional(string, "raw") # zfspool datastores only support raw
        iothread     = optional(bool, false)
        ssd          = optional(bool, false)
        discard      = optional(string, "ignore")
        cache        = optional(string, "none")
        aio          = optional(string, "io_uring")
        backup       = optional(bool, true)
        replicate    = optional(bool, true)
      }))
      # All NICs of the VM; list position is the NIC index (net0, net1, ...).
      network_devices = list(object({
        bridge  = optional(string, "vmbr0")
        model   = optional(string, "virtio")
        vlan_id = optional(number)
        # unset: Proxmox picks one; set it when Puppet needs the MAC before the VM exists
        mac_address = optional(string)
        firewall    = optional(bool, false)
        enabled     = optional(bool, true)
        mtu         = optional(number)
      }))
    }))
  }))
}

locals {
  computed_hosts = {
    for hostname, config in var.hosts : hostname => {
      # If roles is null (omitted), calculate it: sto-role-a1 -> role
      # If roles is explicitly provided (even as []), use the override
      roles          = config.roles != null ? config.roles : [split("-", hostname)[1]]
      extra_policies = config.extra_policies
      proxmox        = config.proxmox
      fqdn           = "${hostname}.${coalesce(config.domain, var.domain)}"
      secret_id      = config.secret_id || config.proxmox != null
    }
  }

  roles = toset(flatten([for k, v in local.computed_hosts : v.roles]))
}
