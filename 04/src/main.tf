# Закомментированные ресурсы были заменены ресурсами из дочернего модуля (Задание 2.4)
# resource "yandex_vpc_network" "develop" {
#   name = var.vpc_name
# }
# resource "yandex_vpc_subnet" "develop" {
#   name           = var.vpc_name
#   zone           = var.default_zone
#   network_id     = yandex_vpc_network.develop.id
#   v4_cidr_blocks = var.default_cidr
# }

data "template_file" "cloudinit" {
  template = file("${path.module}/cloud-init.yml")

  vars = {
    username       = var.vm_user_name
    ssh_public_key = var.vms_ssh_root_key
  }
}

module "marketing" {
  source         = "git::https://github.com/udjin10/yandex_compute_instance.git?ref=main"
  env_name       = "develop"
  # network_id     = module.vpc_dev.vpc_output.1 # Для первого задания
  network_id     = module.vpc_dev.vpc_output.network_id
  subnet_zones   = ["ru-central1-a", "ru-central1-b"]
  subnet_ids     = module.vpc_dev.vpc_output.subnet_ids
  instance_name  = "marketing-vm"
  instance_count = 1
  image_family   = "ubuntu-2004-lts"
  public_ip      = true

  labels = {
    owner   = "mike",
    project = "marketing"
  }

  metadata = {
    user-data          = data.template_file.cloudinit.rendered
    serial-port-enable = 1
  }

}

module "analytics" {
  source         = "git::https://github.com/udjin10/yandex_compute_instance.git?ref=main"
  env_name       = "stage"
  # network_id     = module.vpc_dev.vpc_output.1 # Для первого задания
  network_id     = module.vpc_dev.vpc_output.network_id
  subnet_zones   = ["ru-central1-a"]
  subnet_ids     = module.vpc_dev.vpc_output.subnet_ids
  instance_name  = "analytics-vm"
  instance_count = 1
  image_family   = "ubuntu-2004-lts"
  public_ip      = true

  metadata = {
    user-data          = data.template_file.cloudinit.rendered
    serial-port-enable = 1
  }

}

module "vpc_dev" {
  source = "./vpc"
  vpc_name = "my_vpc"
  # default_cidr = [ "10.0.2.0/24" ]
  # default_zone = "ru-central1-a"
  my_vpc_subnets = [
    { zone = "ru-central1-a", cidr = "10.0.1.0/24" },
    { zone = "ru-central1-b", cidr = "10.0.2.0/24" },
    { zone = "ru-central1-d", cidr = "10.0.3.0/24" },
  ]
}

output "vpc_network_data" {
  value = [ module.vpc_dev.vpc_output ]
}

output "cloudinit" {
  value = "\n${data.template_file.cloudinit.rendered}"
}
