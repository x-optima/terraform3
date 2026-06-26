# Домашнее задание к занятию «Управляющие конструкции в коде Terraform»

### Цели задания

1. Отработать основные принципы и методы работы с управляющими конструкциями Terraform.
2. Освоить работу с шаблонизатором Terraform (Interpolation Syntax).

------

### Чек-лист готовности к домашнему заданию

1. Зарегистрирован аккаунт в Yandex Cloud. Использован промокод на грант.
2. Установлен инструмент Yandex CLI.
3. Доступен исходный код для выполнения задания в директории [**03/src**](https://github.com/netology-code/ter-homeworks/tree/main/03/src).
4. Любые ВМ, использованные при выполнении задания, должны быть прерываемыми, для экономии средств.

------

### Внимание!! Обязательно предоставляем на проверку получившийся код в виде ссылки на ваш github-репозиторий!
Убедитесь что ваша версия **Terraform** ~>1.12.0
Теперь пишем красивый код, хардкод значения не допустимы!
------

### Задание 1

1. Изучите проект.
2. Инициализируйте проект, выполните код. 


Приложите скриншот входящих правил «Группы безопасности» в ЛК Yandex Cloud .


<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Изучим проект. Видим  шаблон для динамического создания Security Group в Yandex Cloud. Правила задаются переменными, а не хардкодятся в ресурсе. Разрешаются входящие порты 22,80,443 и исходящие - все порты.   
2) Изменим файл providers.tf. Внесем в него ***required_version = ">=1.12.0"*** , ***service_account_key_file = file("~/.authorized_key.json")***
3) Добавим файл с обласными  перемеенными ***terraform.tfvars***.  
4) Запускаем ***terraform init***, ***plan***, ***apply***. Инфраструктуратразворачивается.  
5) На странице в ЛК видим группу безопасности ***example_dynamic*** с входящими правилами и открытыми портами 80,22, 443.   


Файлы.    
<a href="providers.tf" target="_blank"> providers.tf </a>  



Скриншоты.  

![Задание 1. Скриншот 1](screenshots/scr1_1.png)  
![Задание 1. Скриншот 2](screenshots/scr1_2.png)  

------

### Задание 2

1. Создайте файл count-vm.tf. Опишите в нём создание двух **одинаковых** ВМ  web-1 и web-2 (не web-0 и web-1) с минимальными параметрами, используя мета-аргумент **count loop**. Назначьте ВМ созданную в первом задании группу безопасности.(как это сделать узнайте в документации провайдера yandex/compute_instance )
2. Создайте файл for_each-vm.tf. Опишите в нём создание двух ВМ для баз данных с именами "main" и "replica" **разных** по cpu/ram/disk_volume , используя мета-аргумент **for_each loop**. Используйте для обеих ВМ одну общую переменную типа:
```
variable "each_vm" {
  type = list(object({  vm_name=string, cpu=number, ram=number, disk_volume=number }))
}
```  
При желании внесите в переменную все возможные параметры.
3. ВМ, описанные в файле count-vm.tf, должны создаваться после ВМ, описанных в файле for_each-vm.tf.
4. Используйте функцию file в local-переменной для считывания ключа ~/.ssh/id_rsa.pub и его последующего использования в блоке metadata, взятому из ДЗ 2.
5. Инициализируйте проект, выполните код.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создаём файл ***count-vm.tf***. Опишем в нём блок ***resource "yandex_compute_instance" "web"***. Укажем ***count = 2*** по числу ВМ. Это мета-аргумент Terraform, который реализует циклическое создание ресурса.  
2) Присвоение имён выполним с использованием ***count.index*** следующим образом ***"web-${count.index + 1}"***. Значение ***count.index*** начинается с ***0***. 
3) Будут созданы две одинаковые ВМ ***web-1*** и ***web-2***. Локальная переменная ***ssh_public_key*** объявляется с ***file("~/.ssh/yandex.pub")***.
   Она применяется в ***metadata.sh-keys*** в обоих файлах в виде и ***ubuntu:${local.ssh_public_key}***.  
4) Создаём файл ***for_each-vm.tf***. Объявим локальную переменную ***ssh_public_key*** и присвоим ей значение публичного ключа из файла.    
5) В файле ***variables.tf*** описываем переменую ***each_vm*** и наполняем её значениями для ***main*** и ***replica***. Для образов используем отдельные переменные, чтобы не хардкодить.  
6) Для ***for_each*** удобнее превратить список в ***map*** по имени виртуальной машины. Тогда можно обращаться к ***each.value.cpu, each.value.ram, each.value.disk_volume***, а имена будут ***main*** и ***replica***.
7) Будут созданы две разные ВМ ***main*** и ***replica***
8) В файле ***main.tf*** задаем источники образов ОС отдельно для **web*** и ***db*** машин.  
9) В файле ***terraform.tfvars*** задаём начальные значения переменным семейства образов ОС ***web_image_family*** и ***db_image_family***.  
10) В файле ***count-vm.tf*** ***depends_on = [yandex_compute_instance.db]*** 
11) Для ВМ задаем группу безопасности через ***security_group_ids***.  
12) Запускаем ***terraform fmt***, ***terraform validate***, ***terraform plan***, ***terraform apply***.
13) Смотрим состояние ЛК в Yandex Cloud.  Ok.
14) Удаляем ресурсы ***terraform destroy***.  


Файлы.    
<a href="count-vm.tf" target="_blank"> count-vm.tf </a>  
<a href="for_each-vm.tf" target="_blank"> for_each-vm.tf </a>  
<a href="variables.tf" target="_blank"> variables.tf </a>  
<a href="main.tf" target="_blank"> main.tf </a>  

Скриншоты.  

![Задание 2. Скриншот 1](screenshots/scr2_1.png)  
![Задание 2. Скриншот 2](screenshots/scr2_2.png)  
![Задание 2. Скриншот 3](screenshots/scr2_3.png)  


------

### Задание 3

1. Создайте 3 одинаковых виртуальных диска размером 1 Гб с помощью ресурса yandex_compute_disk и мета-аргумента count в файле **disk_vm.tf** .
2. Создайте в том же файле **одиночную**(использовать count или for_each запрещено из-за задания №4) ВМ c именем "storage"  . Используйте блок **dynamic secondary_disk{..}** и мета-аргумент for_each для подключения созданных вами дополнительных дисков.

<span style="color:red"> 

## Ответ  
<span style="color:black">

Файлы.    
<a href="disk-vm.tf" target="_blank"> disk-vm.tf </a>  


1) Создаём файл ***disk-vm.tf***. Опишем в нём блок ***resource "yandex_compute_disk" "storage_disk"***. Укажем ***count = 3*** по числу дисков. Создадим диски ращмером 1 Гб каждый ***size = 1***. Диски должны быть в той же зоне, что и ВМ, потому что дополнительный диск можно подключить только к ВМ из той же зоны доступности.
2) Создаём ВМ ***resource "yandex_compute_instance" "storage"***.  
3) Блок ***dynamic "secondary_disk"*** и мета-аргумент ***for_each*** внутри ресурса ***yandex_compute_instance "storage"*** пробегает по коллекции ***yandex_compute_disk.storage_disk*** и создаёт отдельный вложенный ***secondary_disk*** для каждого диска. Внутри блока ***secondary_disk.value.id*** — это ID текущего диска, который и передаётся в ***disk_id***.  
4) Запускаем ***terraform plan***, ***terraform apply***. Получаем ошибку квотирования на выдачу публичных IP адресов.Вероятно из-за ***nat=true***
5) Установим ***nat=false*** на всех ВМ.   
5) Смотрим состояние ЛК в Yandex Cloud.  Диски и ВМ ***storage*** присутствуют.  
6) Удаляем ресурсы ***terraform destroy***. 



Скриншоты.  

![Задание 3. Скриншот 1](screenshots/scr3_1.png)  
![Задание 3. Скриншот 2](screenshots/scr3_2.png)  
![Задание 3. Скриншот 3](screenshots/scr3_3.png)  
![Задание 3. Скриншот 4](screenshots/scr3_4.png) 


------

### Задание 4

1. В файле ansible.tf создайте inventory-файл для ansible.
Используйте функцию tepmplatefile и файл-шаблон для создания ansible inventory-файла из лекции.
Готовый код возьмите из демонстрации к лекции [**demonstration2**](https://github.com/netology-code/ter-homeworks/tree/main/03/demo).
Передайте в него в качестве переменных группы виртуальных машин из задания 2.1, 2.2 и 3.2, т. е. 5 ВМ.
2. Инвентарь должен содержать 3 группы и быть динамическим, т. е. обработать как группу из 2-х ВМ, так и 999 ВМ.
3. Добавьте в инвентарь переменную  [**fqdn**](https://cloud.yandex.ru/docs/compute/concepts/network#hostname).
``` 
[webservers]
web-1 ansible_host=<внешний ip-адрес> fqdn=<полное доменное имя виртуальной машины>
web-2 ansible_host=<внешний ip-адрес> fqdn=<полное доменное имя виртуальной машины>

[databases]
main ansible_host=<внешний ip-адрес> fqdn=<полное доменное имя виртуальной машины>
replica ansible_host<внешний ip-адрес> fqdn=<полное доменное имя виртуальной машины>

[storage]
storage ansible_host=<внешний ip-адрес> fqdn=<полное доменное имя виртуальной машины>
```
Пример fqdn: ```web1.ru-central1.internal```(в случае указания переменной hostname(не путать с переменной name)); ```fhm8k1oojmm5lie8i22a.auto.internal```(в случае отсутвия перменной hostname - автоматическая генерация имени,  зона изменяется на auto). нужную вам переменную найдите в документации провайдера или terraform console.
4. Выполните код. Приложите скриншот получившегося файла. 

Для общего зачёта создайте в вашем GitHub-репозитории новую ветку terraform-03. Закоммитьте в эту ветку свой финальный код проекта, пришлите ссылку на коммит.   
**Удалите все созданные ресурсы**.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Описываем файл шаблона ***inventory.tftpl***. Будет три динамические секции ***websevers***, ***databases***, ***storage***. В каждой секции при помощи цикла ***for*** описываем записи c именем ВМ и ***fqdn***.  
2) В файле ***ansible.tf*** создаем инвентаризационный файл используя шаблон ***inventory.tftpl*** и ресурс ***resource "local_file" "ansible_inventory"***.  
3) Для каждой ВМ в ***inventory*** добавлены ***ansible_host*** и ***fqdn***, где ***fqdn*** берётся из атрибута ***fqdn*** ресурса ***yandex_compute_instance***.
4) Запускаем проект. Получаем ошибку, связанную со скоростью создания публичных IP-адресов. 
5) Устанавливаем для всех ВМ ***nat=false***. Ощиюка исчезает.
6) Проверяем наличие и содержание файла ***inventory.ini***. Получили ***ini*** без IP-адресов, так как отключил nat. 
7) Возвращаем ***nat=true*** дя всех 5 ВМ. Запускаем команду ***terraform apply -parallelism=1 *** .  Снова получили ошибку квоты IP.
8) Заходим  в ЛК в раздел ***КВОТЫ*** . Видим, что квота на адрсас составляет 10. Значит делоне вколичестве а в скорости создания ресурсов. Пишем в Техподдержку заявку. Получаем ответ о том что ***vpc.externalAddressesCreation.rate*** это внутреннее ограничение Virtual Private Cloud, её нельзя изменить, а единственный вариант — повторять создание ресурсов через некоторое время или использовать NAT‑инстанс / NAT‑шлюз.  
9) Выключаем ***nat= false***. В ***ansible.tf*** меняем способ присвоения IP на внутренние применяя функцию ***coalesce***. Шаблон оставляем прежним. Теперь ***ansible_host*** получает внутренний ***IP***, а ***fqdn*** по‑прежнему берётся из атрибута ***fqdn*** ресурса ***yandex_compute_instance***.  
10) Запускаем ***terraform apply*** и смотрим ***inventory.ini***. Ok.  





Файлы.    
<a href="ansible.tf" target="_blank"> ansible.tf </a>  
<a href="inventory.tftpl" target="_blank"> inventory.tftpl </a>  
<a href="inventory.ini" target="_blank"> inventory.ini </a>  


Скриншоты.  

![Задание 4. Скриншот 1](screenshots/scr4_1.png)  
![Задание 4. Скриншот 2](screenshots/scr4_2.png)  
![Задание 4. Скриншот 3](screenshots/scr4_3.png)  
![Задание 4. Скриншот 4](screenshots/scr4_4.png)  
![Задание 4. Скриншот 5](screenshots/scr4_5.png)  
![Задание 4. Скриншот 6](screenshots/scr4_6.png)  
![Задание 4. Скриншот 7](screenshots/scr4_7.png)  
![Задание 4. Скриншот 8](screenshots/scr4_8.png)  


------

## Дополнительные задания (со звездочкой*)

**Настоятельно рекомендуем выполнять все задания со звёздочкой.** Они помогут глубже разобраться в материале.   
Задания со звёздочкой дополнительные, не обязательные к выполнению и никак не повлияют на получение вами зачёта по этому домашнему заданию. 

### Задание 5* (необязательное)
1. Напишите output, который отобразит ВМ из ваших ресурсов count и for_each в виде списка словарей :
``` 
[
 {
  "name" = 'имя ВМ1'
  "id"   = 'идентификатор ВМ1'
  "fqdn" = 'Внутренний FQDN ВМ1'
 },
 {
  "name" = 'имя ВМ2'
  "id"   = 'идентификатор ВМ2'
  "fqdn" = 'Внутренний FQDN ВМ2'
 },
 ....
...итд любое количество ВМ в ресурсе(те требуется итерация по ресурсам, а не хардкод) !!!!!!!!!!!!!!!!!!!!!
]
```
Приложите скриншот вывода команды ```terrafrom output```.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создаём файл ***outputs.tf*** и в нём описываем ***output "vms_info"***.  
2) Запускам проект ***terraform apply***.  
3) Запускаем команду ***terraform output***.    

Скриншоты.  

![Задание 5. Скриншот 1](screenshots/scr5_1.png)  


------

### Задание 6* (необязательное)

1. Используя null_resource и local-exec, примените ansible-playbook к ВМ из ansible inventory-файла.
Готовый код возьмите из демонстрации к лекции [**demonstration2**](https://github.com/netology-code/ter-homeworks/tree/main/03/demo).
3. Модифицируйте файл-шаблон hosts.tftpl. Необходимо отредактировать переменную ```ansible_host="<внешний IP-address или внутренний IP-address если у ВМ отсутвует внешний адрес>```.

Для проверки работы уберите у ВМ внешние адреса(nat=false). Этот вариант используется при работе через bastion-сервер.
Для зачёта предоставьте код вместе с основной частью задания.


<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создаём новую ветку ***git*** командой ***git checkout -b terraform-03***.  
2) По условию убрал ***nat = false*** у всех ВМ.  
3) Так как в предыдущем задании возникли пролемы с публичными IP-адресами, в ***ansible.tf*** уже есть логика выбора адреса с  функцией ***coalesce***. Переименуем существующий файл ***inventory.tftpl*** в ***hosts.tftpl***. Используем поле ***ip*** как универсальный источник адреса. Terraform запишет в ***inventory.ini*** уже посчитанное поле ***ip*** без жёсткой привязки к ***nat_ip_address*** либо внутреннему ***ip_address***.     
4) Добавляем код запуска ***Ansible*** в файле ***ansible.tf***. Используем ***terraform_data*** как обёртку вокруг ***local-exec***. При помощи ***depends_on*** ждём создания всех ВМ и генерации ***inventory.ini*** а потом запустится ***Ansible***. Добавляем приватный ключ в ***ssh-agent***. Запускаем плейбук ***ansible-playbook -i inventory.ini test.yml***. ***triggers_replace*** заставляет Terraform заново выполнять ресурс при изменении ***inventory.ini*** или *-***test.yml***.  
5) Файл ***test.yml*** возьмём из метополжения по условию задания.  
6) Запускаем ***terraform plan*** и ***terraform apply***.  
7) При выполнении ***test.yml*** хосты недоступны по ***SSH*** с моей локальной машины, так как используются только внутренние адреса без ***bastion-серевера***.  
7) Проверяем состояние ***inventory.ini***.  

   
  
Файлы.    
<a href="./hosts.tftpl" target="_blank"> hosts.tftpl </a>  
<a href="./inventory.tf" target="_blank"> inventory.tf </a>  
<a href="./ansible.tf" target="_blank"> ansible.tf </a>  
<a href="./inventory.ini" target="_blank"> inventory.ini </a>  



Скриншоты.  

![Задание 6. Скриншот 1](screenshots/scr6_1.png)  
![Задание 6. Скриншот 2](screenshots/scr6_2.png)  
![Задание 6. Скриншот 3](screenshots/scr6_3.png)  
![Задание 6. Скриншот 4](screenshots/scr6_4.png) 

---

### Задание 7* (необязательное)
Ваш код возвращает вам следущий набор данных: 
```
> local.vpc
{
  "network_id" = "enp7i560tb28nageq0cc"
  "subnet_ids" = [
    "e9b0le401619ngf4h68n",
    "e2lbar6u8b2ftd7f5hia",
    "b0ca48coorjjq93u36pl",
    "fl8ner8rjsio6rcpcf0h",
  ]
  "subnet_zones" = [
    "ru-central1-a",
    "ru-central1-b",
    "ru-central1-c",
    "ru-central1-d",
  ]
}
```
Предложите выражение в terraform console, которое удалит из данной переменной 3 элемент из: subnet_ids и subnet_zones.(значения могут быть любыми) Образец конечного результата:
```
> <некое выражение>
{
  "network_id" = "enp7i560tb28nageq0cc"
  "subnet_ids" = [
    "e9b0le401619ngf4h68n",
    "e2lbar6u8b2ftd7f5hia",
    "fl8ner8rjsio6rcpcf0h",
  ]
  "subnet_zones" = [
    "ru-central1-a",
    "ru-central1-b",
    "ru-central1-d",
  ]
}
```
<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Выражение может выглядеть так:

{
  network_id   = local.vpc.network_id
  subnet_ids   = concat(
    slice(local.vpc.subnet_ids, 0, 2),
    slice(local.vpc.subnet_ids, 3, length(local.vpc.subnet_ids))
  )
  subnet_zones = concat(
    slice(local.vpc.subnet_zones, 0, 2),
    slice(local.vpc.subnet_zones, 3, length(local.vpc.subnet_zones))
  )
}

Используется комбинация ***slice + concat***, чтобы вырезать элемент с индексом 2 (третий) из списков ***subnet_ids*** и ***subnet_zones***.  
***slice(list, 0, 2)*** берёт элементы с индексами 0 и 1.  
***slice(list, 3, length(list))*** берёт элементы с индексами 3 и дальше.  
***concat()*** склеивает оба фрагмента в новый список без элемента с индексом 2.  
2) Создадим файл locals.tf и обьявим в нём перемнную ***local.vpc***.  
3) Переходим в консоль ***terraform console***.  
4) Просмотрим переменную ***>local.vpc***.    
5) Вводим команды выше и получаем результат.  



Файлы.    
<a href="./locals.tf" target="_blank"> locals.tf </a>  

Скриншоты.  

![Задание 7. Скриншот 1](screenshots/scr7_1.png)  
![Задание 7. Скриншот 2](screenshots/scr7_2.png)  

---

### Задание 8* (необязательное)
Идентифицируйте и устраните намеренно допущенную в tpl-шаблоне ошибку. Обратите внимание, что terraform сам сообщит на какой строке и в какой позиции ошибка!
```
[webservers]
%{~ for i in webservers ~}
${i["name"]} ansible_host=${i["network_interface"][0]["nat_ip_address"] platform_id=${i["platform_id "]}}
%{~ endfor ~}
```

<span style="color:red"> 

## Ответ  
<span style="color:black">

1) Создадим файл шаблона ***brokern.tftpl*** и перенесём в него шаблон из задания.  
2) Создадим файл ***tpl-test.tf*** и опишем в нём ресурс  ***resource "local_file" "tpl_test_broken"***.  
3) При запуске Terraform попытается разобрать с ***broken.tftpl***.  
4) Найдём ошибку при помощи ***terraform plan***.  
5) Видим ошибку в файле ***broken.tftpl*** в строке 3, позиции 85–86 внутри нашей конструкции. Нет закрывающей ***}*** в первой подстановке после ***${i["network_interface"][0]["nat_ip_address"]}*** и в ключе ***"platform_id "*** лишний пробел.
6) Исправляем. Перезапускаем. Видим, что ошибка синтаксиса исезла, но возникла другая, так ка это моделирование.   

Файлы.    
<a href="./broken.tftpl" target="_blank"> broken.tftpl </a>  
<a href="tpl-test.tf" target="_blank"> tpl-test.tf </a> 

Скриншоты.  

![Задание 8. Скриншот 1](screenshots/scr8_1.png)  
![Задание 8. Скриншот 2](screenshots/scr8_2.png)  


---

### Задание 9* (необязательное)
Напишите  terraform выражения, которые сформируют списки:
1. ["rc01","rc02","rc03","rc04",rc05","rc06",rc07","rc08","rc09","rc10....."rc99"] т.е. список от "rc01" до "rc99"
2. ["rc01","rc02","rc03","rc04",rc05","rc06","rc11","rc12","rc13","rc14",rc15","rc16","rc19"....."rc96"] те список от "rc01" до "rc96", пропуская все номера, заканчивающиеся на "0","7", "8", "9", за исключением "rc19"

<span style="color:red"> 

## Ответ  
<span style="color:black">



1) ***Список rc01 … rc99***:  

[for i in range(1, 100) : format("rc%02d", i)]  

***range(1, 100) даёт числа 1…99***.  
***format("rc%02d", i)*** превращает их в строки ***rc01, rc02, …, rc99***.  

2) ***Список rc01 … rc96 с пропусками (кроме rc19)***:

[for i in range(1, 97) : format("rc%02d", i)
  if (
    i == 19 ||
    !contains([0, 7, 8, 9], i % 10)
  )
]  

Логика:  
***i % 10*** — последняя цифра числа.  
***contains([0,7,8,9], i % 10)*** — «число оканчивается на 0,7,8,9».  
***!contains()** — исключаются такие числа.  
***i == 19*** добавляет ***19*** обратно, несмотря на то, что оно заканчивается на 9.  

3) Запишем выражения в файл ***locals.tf*** с именами ***rc_all*** и ***rc_filtered***.    
4) Запустим ***terraform validate***, ***terraform console***.
5) Проверим вывод ***local.rc_all***, ***local.rc_filtered***.  

Файлы.    
<a href="./locals.tf" target="_blank"> locals.tf </a>  

Скриншоты.  

![Задание 9. Скриншот 1](screenshots/scr9_1.png)  
![Задание 9. Скриншот 2](screenshots/scr9_2.png)  


