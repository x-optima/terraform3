#ouputs.tf 

# Вывод список ВМ, созданных в count-vm и for_each-vm.
output "vms_info" {
  description = "Список ВМ с name, id и fqdn из ресурсов web (count) и db (for_each)"

  value = concat(
    [
      # Перебираем все ВМ из ресурса web, который создан с помощью count
      # Для каждой ВМ формируем объект с именем, идентификатором и внутренним fqdn
      for vm in yandex_compute_instance.web : {
        name = vm.name
        id   = vm.id
        fqdn = vm.fqdn
      }
    ],
    [
      # Перебираем все ВМ из ресурса db, который создан с помощью for_each
      # "_" означает, что ключ map нам не нужен, используем только само значение vm
      for _, vm in yandex_compute_instance.db : {
        name = vm.name
        id   = vm.id
        fqdn = vm.fqdn
      }
    ]
  )
}