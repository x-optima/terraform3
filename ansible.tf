#ansible.tf 

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/hosts.tftpl", {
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

#Запуск Ansible

variable "web_provision" {
  type        = bool
  default     = true
  description = "ansible provision switch variable"
}

resource "terraform_data" "web_hosts_provision" {
  count = var.web_provision ? 1 : 0

  depends_on = [
    yandex_compute_instance.web,
    yandex_compute_instance.db,
    yandex_compute_instance.storage,
    local_file.ansible_inventory,
  ]

  provisioner "local-exec" {
    command    = "eval $(ssh-agent) && cat ~/.ssh/yandex | ssh-add -"
    on_failure = continue
  }

  provisioner "local-exec" {
    working_dir = abspath(path.module)

    command = "ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i ${abspath(path.module)}/inventory.ini ${abspath(path.module)}/test.yml"

    on_failure  = continue
    environment = {
      ANSIBLE_HOST_KEY_CHECKING = "False"
    }
  }

  triggers_replace = [
    sha1(local_file.ansible_inventory.content),
    filesha1("${abspath(path.module)}/test.yml"),
  ]
}