resource "vault_github_user" "gentoomaniac" {
  user     = "gentoomaniac"
  policies = ["admin"]
}
# ==========================================
# BOOTSTRAP & COMMON RESOURCES
# ==========================================

resource "vault_approle_auth_backend_role" "approle_bootstrap" {
  role_name      = "bootstrap"
  token_policies = ["puppet-common"]
  token_ttl      = var.approle_token_ttl
  token_max_ttl  = var.approle_token_ttl
}

data "vault_policy_document" "puppet_bootstrap" {
  rule {
    path         = "puppet/data/bootstrap/*"
    capabilities = ["read"]
    description  = "bootstrap area for new machines to pick up approle credentials"
  }
}

resource "vault_policy" "puppet_bootstrap" {
  name   = "puppet-bootstrap"
  policy = data.vault_policy_document.puppet_bootstrap.hcl
}

data "vault_policy_document" "puppet_common" {
  rule {
    path         = "puppet/data/common/*"
    capabilities = ["read"]
    description  = "common secrets for all machines managed by puppet"
  }
}

resource "vault_policy" "puppet_role_certbot" {
  name   = "puppet-role-certbot"
  policy = <<EOT
path "puppet/data/common/secret_gentoomaniac_net_cert" {
  capabilities = ["read", "update"]
}
path "puppet/data/common/secret_gentoomaniac_net_key" {
  capabilities = ["read", "update"]
}
path "puppet/data/common/secret_srv_gentoomaniac_net_cert" {
  capabilities = ["read", "update"]
}
path "puppet/data/common/secret_srv_gentoomaniac_net_key" {
  capabilities = ["read", "update"]
}
path "puppet/data/role/certbot/*" {
  capabilities = ["read"]
}
EOT
}

# ==========================================
# DYNAMIC ROLE POLICIES
# ==========================================

data "vault_policy_document" "puppet_roles" {
  for_each = local.roles
  rule {
    path         = "puppet/data/role/${each.key}/*"
    capabilities = ["read"]
  }
}

resource "vault_policy" "puppet_roles" {
  for_each = local.roles
  name     = "puppet-role-${each.key}"
  policy   = data.vault_policy_document.puppet_roles[each.key].hcl
}

# ==========================================
# DYNAMIC FQDN POLICIES
# ==========================================

data "vault_policy_document" "puppet_fqdns" {
  for_each = local.computed_hosts
  rule {
    path         = "puppet/data/fqdn/${each.value.fqdn}/*"
    capabilities = ["read"]
  }
}

resource "vault_policy" "puppet_fqdns" {
  for_each = local.computed_hosts
  name     = each.value.fqdn
  policy   = data.vault_policy_document.puppet_fqdns[each.key].hcl
}

# ==========================================
# DYNAMIC APPROLES
# ==========================================

resource "vault_approle_auth_backend_role" "approles" {
  for_each      = local.computed_hosts
  role_name     = each.value.fqdn
  token_ttl     = var.approle_token_ttl
  token_max_ttl = var.approle_token_ttl

  # Concatenates puppet-common, any role-specific policies, the FQDN policy, and extra policies
  token_policies = concat(
    ["puppet-common"],
    [for role in each.value.roles : "puppet-role-${role}"],
    [each.value.fqdn],
    each.value.extra_policies
  )
}

# ==========================================
# GENERATE APPROLE SECRET IDs
# (Proxmox VMs get theirs through SMBIOS, other hosts with secret_id = true read
# them from the approle_credentials output)
# ==========================================
resource "vault_approle_auth_backend_role_secret_id" "secrets" {
  for_each = { for k, v in local.computed_hosts : k => v if v.secret_id }

  backend   = "approle"
  role_name = vault_approle_auth_backend_role.approles[each.key].role_name
}

# terraform output -json approle_credentials | jq -r '.["<host>"].role_id'
output "approle_credentials" {
  sensitive = true
  value = {
    for k, v in vault_approle_auth_backend_role_secret_id.secrets : k => {
      role_id   = vault_approle_auth_backend_role.approles[k].role_id
      secret_id = v.secret_id
    }
  }
}
