resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content  = <<-EOT
    [gateway]
    edge-gateway-vm ansible_host=${google_compute_instance.fleet["edge-gateway"].network_interface[0].access_config[0].nat_ip} private_ip=${google_compute_instance.fleet["edge-gateway"].network_interface[0].network_ip}

    [app]
    app-worker-vm ansible_host=${google_compute_instance.fleet["app-worker"].network_interface[0].access_config[0].nat_ip} private_ip=${google_compute_instance.fleet["app-worker"].network_interface[0].network_ip}

    [state]
    state-store-vm ansible_host=${google_compute_instance.fleet["state-store"].network_interface[0].access_config[0].nat_ip} private_ip=${google_compute_instance.fleet["state-store"].network_interface[0].network_ip}

    [all:vars]
    ansible_user=${var.ssh_user}
    ansible_ssh_private_key_file=${replace(var.ssh_pub_key_path, ".pub", "")}
    ansible_ssh_common_args='-o StrictHostKeyChecking=no'
  EOT
}

output "gateway_public_url" {
  value = "http://${google_compute_instance.fleet["edge-gateway"].network_interface[0].access_config[0].nat_ip}:8080"
}

output "internal_ips" {
  value = {
    for k, v in google_compute_instance.fleet : k => v.network_interface[0].network_ip
  }
}
