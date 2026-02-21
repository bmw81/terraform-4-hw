resource "yandex_vpc_network" "vpc_dev" {
  name = var.vpc_name
}
resource "yandex_vpc_subnet" "vpc_dev" {
  count = length(var.my_vpc_subnets)

  name           = "${var.vpc_name}-${var.my_vpc_subnets[count.index].zone}"
  zone           = var.my_vpc_subnets[count.index].zone
  network_id     = yandex_vpc_network.vpc_dev.id
  v4_cidr_blocks = [var.my_vpc_subnets[count.index].cidr]
}

# Output для Задания 1
# output "vpc_output" {
#  value = [ yandex_vpc_subnet.vpc_dev, yandex_vpc_network.vpc_dev.id, yandex_vpc_subnet.vpc_dev.id ]
# }
 
output "vpc_output" {
  value = {
    network      = yandex_vpc_network.vpc_dev
    network_id   = yandex_vpc_network.vpc_dev.id
    subnets      = yandex_vpc_subnet.vpc_dev[*]
    subnet_ids   = yandex_vpc_subnet.vpc_dev[*].id
    first_subnet_id = yandex_vpc_subnet.vpc_dev[0].id
  }
}