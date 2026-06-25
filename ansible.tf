#ansible.tf 

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/inventory.tftpl", {
    webservers = [
      for vm in yandex_compute_instance.web : {
        name = vm.name
        ip   = coalesce(
          vm.network_interface[0].nat_ip_address,
          vm.network_interface[0].ip_address
        )
        fqdn = vm.fqdn
      }
    ]

    databases = [
      for _, vm in yandex_compute_instance.db : {
        name = vm.name
        ip   = coalesce(
          vm.network_interface[0].nat_ip_address,
          vm.network_interface[0].ip_address
        )
        fqdn = vm.fqdn
      }
    ]

    storage = [
      {
        name = yandex_compute_instance.storage.name
        ip   = coalesce(
          yandex_compute_instance.storage.network_interface[0].nat_ip_address,
          yandex_compute_instance.storage.network_interface[0].ip_address
        )
        fqdn = yandex_compute_instance.storage.fqdn
      }
    ]
  })

  filename = "${path.module}/inventory.ini"
}