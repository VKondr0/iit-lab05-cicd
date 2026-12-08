# Лабораторна робота № 6. Terraform

Цей каталог описує EC2 з Amazon Linux 2023, VPC, публічну підмережу, маршрут до інтернету, security group і SSH-ключ. Після запуску EC2 скрипт user data встановлює Docker. Таймер systemd перевіряє тег latest раз на хвилину та оновлює контейнер, коли образ змінився. Образ збирає пайплайн з лабораторної роботи № 5.

## Перевірка без AWS

З цього каталогу:

```sh
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform test
```

Тести використовують mock-провайдер AWS. Код успішно перевіряється без IAM-доступу та хмарних ресурсів.

## Запуск в AWS

Потрібен AWS-профіль з дозволами EC2 та SSM GetParameter для публічного параметра AMI. Для локального входу зручні тимчасові облікові дані через AWS IAM Identity Center, якщо він налаштований. Якщо потрібен IAM access key за умовою завдання, використайте окремого обмеженого IAM-користувача, збережіть ключ у локальному профілі AWS CLI та відкличте його після роботи. Не додавайте облікові дані до файлів Terraform чи репозиторію.

```sh
ssh-keygen -t ed25519 -f ~/.ssh/iit-lab6
export AWS_PROFILE=YOUR_PROFILE
export TF_VAR_ssh_public_key="$(cat ~/.ssh/iit-lab6.pub)"
terraform init
terraform plan -out=lab6.tfplan
terraform apply lab6.tfplan
terraform output -raw site_url
```

У консолі EC2 знайдіть **Lab-Terraform Instance** у регіоні **us-west-2** (або в заданому через `aws_region`). Перевірте статус Running і відкрийте URL після завершення user data. Якщо потрібен SSH, задайте `TF_VAR_ssh_cidr` зі своєю зовнішньою IPv4-адресою у форматі `A.B.C.D/32` перед запуском plan. Користувач у VM: `ec2-user`. Після перевірки видаліть ресурси:

```sh
terraform destroy
terraform state list
```

## Додатковий workflow

**Lab 06 Terraform AWS** запускається вручну з main. Додайте GitHub environment `lab6-aws`, обмежте його гілкою main і налаштуйте роль AWS, яка довіряє OIDC цього environment. Задайте змінні `LAB6_ROLE_ARN`, `LAB6_STATE_BUCKET`, `LAB6_SSH_PUBLIC_KEY` і, за потреби, `LAB6_AWS_REGION`. Для стану використовується вже створений приватний S3 bucket із версіонуванням. Ролі потрібен доступ до `lab6/terraform.tfstate` і відповідного lockfile, а також права EC2 та SSM для ресурсів із main.tf.

Операція plan тільки показує зміни. Apply і destroy будують та застосовують план із поточного стану в S3. Якщо вже є ресурси в локальному state, спочатку перенесіть стан у той самий S3 backend або видаліть ресурси локально перед роботою з workflow.
