#variables.tf

### variable for yandex account
variable "service_account_key_file" {
  type        = string
  description = "Path to service account key file"
}


###variables for each VM
variable "web_image_family" {
  type        = string
  description = "Image family for web VM"
  default     = "ubuntu-2004-lts"
}

variable "db_image_family" {
  type        = string
  description = "Image family for db VM"
  default     = "ubuntu-2004-lts"
}

variable "each_vm" {
  type = list(object({
    vm_name     = string
    cpu         = number
    ram         = number
    disk_volume = number
  }))

  default = [
    {
      vm_name     = "main"
      cpu         = 2
      ram         = 2
      disk_volume = 20
    },
    {
      vm_name     = "replica"
      cpu         = 4
      ram         = 4
      disk_volume = 30
    }
  ]
}


###cloud vars

variable "cloud_id" {
  type        = string
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/cloud/get-id"
}

variable "folder_id" {
  type        = string
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/folder/get-id"
}

variable "default_zone" {
  type        = string
  default     = "ru-central1-a"
  description = "https://cloud.yandex.ru/docs/overview/concepts/geo-scope"
}
variable "default_cidr" {
  type        = list(string)
  default     = ["10.0.1.0/24"]
  description = "https://cloud.yandex.ru/docs/vpc/operations/subnet-create"
}

variable "vpc_name" {
  type        = string
  default     = "develop"
  description = "VPC network&subnet name"
}