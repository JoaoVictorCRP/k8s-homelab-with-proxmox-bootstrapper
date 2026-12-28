output "nodes" {
  description = "IP address of each cluster node"
  value       = { for k, v in var.nodes : k => v.ip }
}
