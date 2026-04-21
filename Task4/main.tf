terraform {
  required_version = ">= 1.5.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.200"
    }
  }
}

provider "yandex" {
  cloud_id  = "b1gjkjhc6oot36479t2s"
  folder_id = "b1gct771b4rlfmbpj8uj"
  zone      = "ru-central1-d"
}

locals {
  prefix = "future20-dev"
}

data "yandex_compute_image" "ubuntu" {
  family    = "ubuntu-2204-lts"
  folder_id = "standard-images"
}

resource "yandex_vpc_network" "main" {
  name        = "${local.prefix}-network"
  description = "Network for ${local.prefix} demo infrastructure"
}

resource "yandex_vpc_subnet" "main" {
  name           = "${local.prefix}-subnet"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.10.0/24"]
}

resource "yandex_compute_instance" "web" {
  name        = "${local.prefix}-web"
  hostname    = "${local.prefix}-web"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    auto_delete = true

    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      name     = "${local.prefix}-boot-disk"
      type     = "network-hdd"
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.main.id
    nat                = true
    security_group_ids = [yandex_vpc_network.main.default_security_group_id]
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    user-data = <<-EOF
      #cloud-config
      users:
        - name: ubuntu
          groups: sudo
          shell: /bin/bash
          sudo: "ALL=(ALL) NOPASSWD:ALL"
          ssh_authorized_keys:
            - ${file(pathexpand("~/.ssh/id_rsa.pub"))}

      package_update: true
      packages:
        - nginx

      write_files:
        - path: /var/www/html/index.html
          owner: root:root
          permissions: "0644"
          content: |
            <!doctype html>
            <html lang="ru">
              <head>
                <meta charset="utf-8">
                <title>Future 2.0 Terraform demo</title>
              </head>
              <body>
                <h1>Future 2.0 Terraform demo</h1>
                <p>Project: future20</p>
                <p>Environment: dev</p>
                <p>Provisioned by Terraform in Yandex Cloud.</p>
              </body>
            </html>

      runcmd:
        - systemctl enable nginx
        - systemctl restart nginx
    EOF
  }
}
