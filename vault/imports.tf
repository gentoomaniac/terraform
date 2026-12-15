# ==========================================
# STATE REBUILD (2026-12-13)
# The state in MinIO was overwritten with a pre-March local state. These blocks import
# everything that exists in Vault and Proxmox into an emptied state. Secret IDs can't be
# imported; Terraform creates new ones and writes them to the VMs' SMBIOS.
# Hosts and roles added after the rebuild don't exist yet: list them in new_hosts and new_roles.
# ==========================================

locals {
  new_hosts      = ["gentoobox", "sto-plex-a1", "sto-dmz-a1"]
  imported_hosts = { for k, v in local.computed_hosts : k => v if !contains(local.new_hosts, k) }
  new_roles      = ["dmz"]
}

import {
  to = vault_github_user.gentoomaniac
  id = "auth/github/map/users/gentoomaniac"
}

import {
  to = vault_approle_auth_backend_role.approle_bootstrap
  id = "auth/approle/role/bootstrap"
}

import {
  to = vault_policy.puppet_bootstrap
  id = "puppet-bootstrap"
}

import {
  to = vault_policy.puppet_role_certbot
  id = "puppet-role-certbot"
}

import {
  for_each = setsubtract(local.roles, local.new_roles)
  to       = vault_policy.puppet_roles[each.key]
  id       = "puppet-role-${each.key}"
}

import {
  for_each = local.imported_hosts
  to       = vault_policy.puppet_fqdns[each.key]
  id       = each.value.fqdn
}

import {
  for_each = local.imported_hosts
  to       = vault_approle_auth_backend_role.approles[each.key]
  id       = "auth/approle/role/${each.value.fqdn}"
}

import {
  for_each = { for k, v in local.imported_hosts : k => v if v.proxmox != null }
  to       = proxmox_virtual_environment_vm.vault_smbios[each.key]
  id       = "${var.pve_node}/${each.value.proxmox.vm_id}"
}
