hosts = {
  "sto-dockerhost-a1" = {}
  # XPS 9570 laptop, run-puppet from ~/git/xps9570
  "gentoobox" = {
    roles     = []
    domain    = "clients.gentoomaniac.net"
    secret_id = true
  }
  "sto-dev-a1" = {
    proxmox = {
      vm_id         = 102
      memory        = 16384
      on_boot       = true
      startup_order = 99
      cpu = {
        cores = 4
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 25, iothread = true },
        { interface = "scsi1", datastore_id = "ssd1", size = 260, iothread = true },
      ]
      network_devices = [
        { model = "e1000", firewall = true },
        { firewall = true, bridge = "vmbr1" },
      ]
    }
  }
  "sto-infra-a1" = {
    extra_policies = ["puppet-role-certbot"]
  }
  "sto-infra-b1" = {
    extra_policies = ["puppet-role-certbot"]
    proxmox = {
      vm_id         = 112
      memory        = 8192
      on_boot       = true
      startup_order = 1
      cpu = {
        cores = 2
        type  = "host"
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 20 },
        { interface = "scsi2", datastore_id = "local-zfs", size = 5 },
      ]
      network_devices = [
        { firewall = true },
      ]
    }
  }
  "sto-coredns-a1" = {}
  # DMZ (VLAN 107) for public services, Puppet role dmz. Installed on the LAN first (PXE stays
  # out of the DMZ); a reinstall needs the vlan_id removed for the time being.
  "sto-dmz-a1" = {
    proxmox = {
      vm_id         = 130
      memory        = 4096
      on_boot       = true
      startup_order = 999
      cpu = {
        cores = 2
        type  = "host"
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 20 },
        { interface = "scsi1", datastore_id = "local-zfs", size = 5 },
      ]
      network_devices = [
        { firewall = true, mac_address = "BC:24:11:EE:B9:E4", vlan_id = 107 },
      ]
    }
  }
  "sto-coredns-c1" = {
    proxmox = {
      vm_id         = 109
      memory        = 4096
      on_boot       = true
      startup_order = 1
      cpu = {
        cores = 2
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 20 },
        { interface = "scsi1", datastore_id = "local-zfs", size = 5 },
      ]
      network_devices = [
        { firewall = true },
      ]
    }
  }
  "sto-grafana-a1" = {}
  # physical Lenovo, not on Proxmox: role_id and secret_id from the approle_credentials output
  # go to /etc/vault_role_id and /etc/vault_secret_id when it is installed
  "sto-plex-a1" = {
    secret_id = true
  }
  "sto-nzbget-b1" = {
    proxmox = {
      vm_id         = 113
      memory        = 8192
      on_boot       = true
      startup_order = 999
      cpu = {
        cores = 4
        type  = "host"
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 20 },
        { interface = "scsi1", datastore_id = "ssd1", size = 5 },
      ]
      network_devices = [
        { firewall = true },
        { firewall = false, bridge = "vmbr1" },
      ]
    }
  }
  "sto-palworld-a1" = {
    proxmox = {
      vm_id         = 100
      memory        = 32768
      on_boot       = true
      startup_order = 999
      cpu = {
        cores = 4
        type  = "host"
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 20, iothread = true },
        { interface = "scsi1", datastore_id = "local-zfs", size = 32 },
      ]
      network_devices = [
        { firewall = true },
      ]
    }
  }
  "sto-vault-a1" = {}
  "sto-vault-b1" = {
    proxmox = {
      vm_id         = 105
      memory        = 4096
      on_boot       = true
      startup_order = 1
      cpu = {
        cores = 2
        type  = "host"
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 20 },
        { interface = "scsi1", datastore_id = "local-zfs", size = 5 },
      ]
      network_devices = [
        { firewall = true },
      ]
    }
  }
  "sto-homeassistant-a1" = {
    proxmox = {
      vm_id         = 120
      memory        = 8192
      on_boot       = true
      startup_order = 1
      cpu = {
        cores = 2
        type  = "host"
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 20 },
        { interface = "scsi1", datastore_id = "local-zfs", size = 20 },
      ]
      network_devices = [
        { firewall = true },
      ]
    }
  }
   "sto-grafana-b1" = {
    proxmox = {
      vm_id         = 114
      memory        = 8192
      on_boot       = true
      startup_order = 1
      cpu = {
        cores = 2
        type  = "host"
      }
      disks = [
        { interface = "scsi0", datastore_id = "nvme0", size = 20 },
        { interface = "scsi2", datastore_id = "ssd1", size = 100 },
      ]
      network_devices = [
        { firewall = true },
      ]
    }
  }
}
