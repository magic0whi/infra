output "instance_self_link" {
  value = google_compute_instance.node.self_link
}

output "instance_id" {
  value = google_compute_instance.node.instance_id
}

output "public_ip" {
  value = google_compute_instance.node.network_interface[0].access_config[0].nat_ip
}
