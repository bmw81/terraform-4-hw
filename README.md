# Домашнее задание к занятию "`Продвинутые методы работы с Terraform`" - `Белов Михаил`

### Цели задания
1. Научиться использовать модули.
2. Отработать операции state.
3. Закрепить пройденный материал.

### Чек-лист готовности к домашнему заданию

1. Зарегистрирован аккаунт в Yandex Cloud. Использован промокод на грант.
2. Установлен инструмент Yandex CLI.
3. Исходный код для выполнения задания расположен в директории [04/src](/04/src)
4. Любые ВМ, использованные при выполнении задания, должны быть прерываемыми, для экономии средств.

---

### Задание 1

1. Возьмите из [демонстрации к лекции](/04/demonstration1/) готовый код для создания с помощью двух вызовов remote-модуля -> двух ВМ, относящихся к разным проектам(marketing и analytics) используйте labels для обозначения принадлежности. 

`В root-модуле прописал два модуля для создания ВМ с именами:`

`instance_name  = "marketing-vm"`

`instance_name  = "analytics-vm"`

В файле cloud-init.yml необходимо использовать переменную для ssh-ключа вместо хардкода. 
```
ssh_authorized_keys:
      - ${ssh_public_key}
```
Передайте ssh-ключ в функцию template_file в блоке vars ={}. Воспользуйтесь [примером](https://grantorchard.com/dynamic-cloudinit-content-with-terraform-file-templates/). 
```
data template_file "cloudinit" {
  template = file("${path.module}/cloud-init.yml")

  vars = {
    username           = var.vm_user_name
    ssh_public_key     = var.vms_ssh_root_key
  }
}
```
Обратите внимание, что ssh-authorized-keys принимает в себя список, а не строку.

[Файл root-модуля (main.tf)](/04/src/main.tf)

[Файл первичной настройки инфраструктуры (cloud-init.yml)](/04/src/cloud-init.yml)

![VMs created](/img/vms_created.png)

2. Добавьте в файл cloud-init.yml установку nginx.
```
packages:
  - nano
  - nginx
```
3. Предоставьте скриншот подключения к консоли и вывод команды sudo nginx -t, скриншот консоли ВМ yandex cloud с их метками. 

`Подключиться с ВМ через SSH и задать пароль для пользователя "ubuntu":`
```
ssh -l ubuntu <VM_Public_IP>
sudo -i
passwd ubuntu
exit
```
`В серийной консоли подключиться под пользователем "ubuntu":`
![Serial console](/img/serial_console.png)
```
sudo nginx -t
```
![Nginx in VM](/img/nginx_in_vm.png)

Откройте terraform console и предоставьте скриншот содержимого модуля. Пример: > module.marketing_vm

![Module marketing](/img/module_marketing.png)
![Module marketing-2](/img/module_marketing-2.png)
![Module marketing-3](/img/module_marketing-3.png)

---

### Задание 2

1. Напишите локальный модуль vpc, который будет создавать 2 ресурса: одну сеть и одну подсеть в зоне, объявленной при вызове модуля, например: ru-central1-a.

`Создать директорию ./vpc, в которой разместить файлы:` 
- `main.tf с описанием создаваемых ресурсов`
- `variables.tf, в котором будут объявлены переменные модуля`

2. Вы должны передать в модуль переменные с названием сети, zone и v4_cidr_blocks.

`В root-модуле:`
```
module "vpc_dev" {
  source = "./vpc"
  vpc_name = "my_vpc_subnet"
  default_cidr = [ "10.0.2.0/24" ]
  default_zone = "ru-central1-a"
}

output "vpc_network_data" {
  value = [ module.vpc_dev.vpc_output ]
}
```

3. Модуль должен возвращать в root module с помощью output информацию о yandex_vpc_subnet.

`В main.tf модуля:`
```
output "vpc_output" {
  value = [ yandex_vpc_subnet.vpc_dev ]
}
```

 Пришлите скриншот информации из terraform console о своем модуле. Пример: > module.vpc_dev

![Module output](/img/module_output.png)

4. Замените ресурсы yandex_vpc_network и yandex_vpc_subnet созданным модулем. Не забудьте передать необходимые параметры сети из модуля vpc в модуль с виртуальной машиной.

`Закомментировать блоки ресурсов сети и подсети в root-модуле`
`В дочернем модуле vpc_dev прописать в блок output значения создаваемых сети и подсети:`
```
output "vpc_output" {
  value = [ yandex_vpc_subnet.vpc_dev, yandex_vpc_network.vpc_dev.id, yandex_vpc_subnet.vpc_dev.id ]
}
```
`В root-модуле изменить значения параметров сети и подсети для обеих ВМ:`
```
network_id     = module.vpc_dev.vpc_output.1
subnet_ids     = [ module.vpc_dev.vpc_output.2 ] # У данной переменной в модуле marketing тип = список. Поэтому значение оборачиваем в квадратные скобки
```
5. Сгенерируйте документацию к модулю с помощью terraform-docs.

`Установка terraform-docs:`
```
curl -Lo terraform-docs.tar.gz https://github.com/terraform-docs/terraform-docs/releases/download/v0.19.0/terraform-docs-v0.19.0-linux-amd64.tar.gz
tar -zxvf terraform-docs.tar.gz
chmod +x terraform-docs
sudo mv terraform-docs /usr/local/bin/
```
`Запрос данных:`
```
terraform-docs markdown .
```
![Terraform-docs](/img/terraform-docs.png)

---

### Задание 3

1. Выведите список ресурсов в стейте.
```
terraform state list
```
![State list](/img/state_list.png)

`Получить ID необходимых ресурсов перед удалением:`
```
terraform state show module.analytics.yandex_compute_instance.vm[0]
terraform state show module.marketing.yandex_compute_instance.vm[0]
```
`Также ID создаваемых ресурсов(сетей и ВМ) появляются в консоли после их создания`

2. Полностью удалите из стейта модуль vpc.
```
terraform state rm 'module.vpc_dev'
```
![Removing vps_dev from state](/img/vpc_dev_removing.png)

3. Полностью удалите из стейта модуль vm.

![VMs removing](/img/vms_removing.png)

4. Импортируйте всё обратно. Проверьте terraform plan. Значимых(!!) изменений быть не должно. Приложите список выполненных команд и скриншоты процессы.
```
terraform import 'module.vpc_dev.yandex_vpc_network.vpc_dev' 'enpegjv6midd4bfv0t2l'
terraform import 'module.vpc_dev.yandex_vpc_subnet.vpc_dev' 'e9ba2ju19365agtkpvgj'
terraform import 'module.analytics.yandex_compute_instance.vm[0]' 'fhmbqefk4chjrkl1cn7s'
terraform import 'module.marketing.yandex_compute_instance.vm[0]' 'fhmpt7ns399hph1thjqs'
```
![Import resources](/img/import_resources.png)

---

### Задание 4*

1. Измените модуль vpc так, чтобы он мог создать подсети во всех зонах доступности, переданных в переменной типа list(object) при вызове модуля.

Пример вызова
```
module "vpc_prod" {
  source       = "./vpc"
  env_name     = "production"
  subnets = [
    { zone = "ru-central1-a", cidr = "10.0.1.0/24" },
    { zone = "ru-central1-b", cidr = "10.0.2.0/24" },
    { zone = "ru-central1-c", cidr = "10.0.3.0/24" },
  ]
}

module "vpc_dev" {
  source       = "./vpc"
  env_name     = "develop"
  subnets = [
    { zone = "ru-central1-a", cidr = "10.0.1.0/24" },
  ]
}
```
`В модуле vps изменить тип переменной:`
```
variable "my_vpc_subnets" {
   type = list(object({
     zone = string,
     cidr = string
   }))
 }
```
`Также в этом модуле для создания ресурса подсетей использовать count для работа со списком переданных значений:`
```
resource "yandex_vpc_subnet" "vpc_dev" {
  count = length(var.my_vpc_subnets)

  name           = "${var.vpc_name}-${var.my_vpc_subnets[count.index].zone}"
  zone           = var.my_vpc_subnets[count.index].zone
  network_id     = yandex_vpc_network.vpc_dev.id
  v4_cidr_blocks = [var.my_vpc_subnets[count.index].cidr]
}
```
`Здесь же изменить output:`
```
output "vpc_output" {
  value = {
    network      = yandex_vpc_network.vpc_dev
    network_id   = yandex_vpc_network.vpc_dev.id
    subnets      = yandex_vpc_subnet.vpc_dev[*]
    subnet_ids   = yandex_vpc_subnet.vpc_dev[*].id
    first_subnet_id = yandex_vpc_subnet.vpc_dev[0].id
  }
}
```
`В root-модуле поправить параметры сети и подсетей в ресурсах ВМ в соответствии с новыми output:`
```
network_id     = module.vpc_dev.vpc_output.network_id
subnet_ids     = module.vpc_dev.vpc_output.subnet_ids
```
![Subnets](/img/subnets.png)

---