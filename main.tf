#main.tf

resource "yandex_vpc_network" "develop" {
  name = var.vpc_name
}
resource "yandex_vpc_subnet" "develop" {
  name           = var.vpc_name
  zone           = var.default_zone
  network_id     = yandex_vpc_network.develop.id
  v4_cidr_blocks = var.default_cidr
}

# Source for image for WEB VMs
data "yandex_compute_image" "web" {
  family = var.web_image_family
}
# Source for image for DB VMs
data "yandex_compute_image" "db" {
  family = var.db_image_family
}