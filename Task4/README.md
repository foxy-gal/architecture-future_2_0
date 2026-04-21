# Task4

Короткий Terraform-стенд для Yandex Cloud: сеть, подсеть и одна VM с `nginx`.

## Файлы

- [main.tf](./main.tf)
- [outputs.tf](./outputs.tf)
- [diagram.png](./diagram.png)
- [justification.md](./justification.md)

## Запуск

```bash
export YC_TOKEN=$(yc iam create-token --impersonate-service-account-id ajeij2vn6ql9o0112v13)
export YC_CLOUD_ID=$(yc config get cloud-id)
export YC_FOLDER_ID=$(yc config get folder-id)

terraform init
terraform plan
terraform apply
```
