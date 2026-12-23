# A records for nodes, "<name>.<zone>". Terraform only creates them, seeded with the IP known at apply time;
# ddclient on each host (nixos-configs: machines/_cloud/common/misc.nix) owns the content afterwards.
terraform {
  required_providers {
    cloudflare = { source = "cloudflare/cloudflare" } # version pinned in modules/cloudflare/provider
  }
}
variable "nodes" {
  type        = map(string)
  description = "Node name -> initial public IPv4"
}
variable "zone" {
  type    = string
  default = "proteus11451.online" # const.cloudDomain in nixos-configs
}

# "cloudflare_zone" is the type defined by the provider
# `resource` manages, while `data` is read-only
data "cloudflare_zone" "zone" {
  filter = { name = var.zone }
}

resource "cloudflare_dns_record" "node" {
  for_each = var.nodes
  zone_id  = data.cloudflare_zone.zone.zone_id
  name     = "${each.key}.${var.zone}"
  type     = "A"
  content  = each.value
  ttl      = 1 # automatic
  proxied  = false
  comment  = "Created by Terraform, updated by ddclient"

  lifecycle { ignore_changes = [content] }
}
