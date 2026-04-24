output "network_id" {
  value = yandex_vpc_network.main.id
}

output "subnet_id" {
  value = yandex_vpc_subnet.main.id
}

output "vm_name" {
  value = yandex_compute_instance.web.name
}

output "vm_internal_ip" {
  value = yandex_compute_instance.web.network_interface[0].ip_address
}

output "vm_public_ip" {
  value = yandex_compute_instance.web.network_interface[0].nat_ip_address
}

output "app_url" {
  value = "http://${yandex_compute_instance.web.network_interface[0].nat_ip_address}"
}

output "ssh_command" {
  value = "ssh ubuntu@${yandex_compute_instance.web.network_interface[0].nat_ip_address}"
}
