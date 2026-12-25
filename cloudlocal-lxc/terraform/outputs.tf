# The inventory records, for each guest, whether it is a container or a VM.
resource "local_file" "inventory" {
  filename        = "${path.module}/../ansible/inventory/hosts.yml"
  file_permission = "0644"
  content = templatefile("${path.module}/inventory.tftpl", {
    vm_types        = local.vm_types
    containers      = keys(local.containers)
    prefix          = var.internal_prefix
    admin_user      = var.admin_user
    router_external = split("/", var.router_external_address)[0]
    upstream_dns    = var.upstream_dns
  })
}
