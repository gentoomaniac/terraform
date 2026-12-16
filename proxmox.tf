resource "proxmox_virtual_environment_vm" "vault_smbios" {
  for_each = { for hostname, config in local.computed_hosts : hostname => config if config.proxmox != null }

  node_name = var.pve_node
  name      = each.key
  vm_id     = each.value.proxmox.vm_id

  # Start on boot
  on_boot = each.value.proxmox.on_boot

  # Boot Priority / Startup Order
  startup {
    order = each.value.proxmox.startup_order
  }

  # CPU Cores
  cpu {
    cores = each.value.proxmox.cpu.cores
    type  = each.value.proxmox.cpu.type
  }

  # Memory (in Megabytes)
  memory {
    dedicated = each.value.proxmox.memory
  }

  agent {
    enabled = each.value.proxmox.agent.enabled
    timeout = each.value.proxmox.agent.timeout
    trim    = each.value.proxmox.agent.trim
    type    = "virtio"
  }

  dynamic "disk" {
    for_each = each.value.proxmox.disks
    content {
      interface    = disk.value.interface
      datastore_id = disk.value.datastore_id
      size         = disk.value.size
      file_format  = disk.value.file_format
      iothread     = disk.value.iothread
      ssd          = disk.value.ssd
      discard      = disk.value.discard
      cache        = disk.value.cache
      aio          = disk.value.aio
      backup       = disk.value.backup
      replicate    = disk.value.replicate
    }
  }

  dynamic "network_device" {
    for_each = each.value.proxmox.network_devices
    content {
      bridge      = network_device.value.bridge
      model       = network_device.value.model
      vlan_id     = network_device.value.vlan_id
      mac_address = network_device.value.mac_address
      firewall    = network_device.value.firewall
      enabled     = network_device.value.enabled
      mtu         = network_device.value.mtu
    }
  }

  # Inject the AppRole credentials
  smbios {
    serial  = vault_approle_auth_backend_role.approles[each.key].role_id
    version = vault_approle_auth_backend_role_secret_id.secrets[each.key].secret_id
  }

  # ==========================================
  # THE BULLETPROOF SHIELD
  # ==========================================
  lifecycle {
    # 1. ABSOLUTELY NEVER delete this VM, even if removed from the code
    prevent_destroy = true

    # 2. Never touch the OS or other sensitive settings
    ignore_changes = [
      operating_system, initialization, vga, clone, description, tags
    ]
  }

}
