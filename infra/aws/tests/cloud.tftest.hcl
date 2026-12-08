mock_provider "aws" {}

override_data {
  target = data.aws_ssm_parameter.al2023
  values = { insecure_value = "ami-0123456789abcdef0" }
}

override_resource {
  target = aws_instance.web
  values = { public_ip = "192.0.2.6" }
}

variables {
  ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIDV1P6P4yJ3tApCdrvDx1orB4QYa+atyzoJeG+d6kki lab6-mock"
}

run "plan_without_ssh" {
  command = plan

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.ssh) == 0
    error_message = "SSH must be closed unless a restricted CIDR is supplied."
  }

  assert {
    condition     = aws_instance.web.instance_type == "t3.micro" && aws_vpc_security_group_ingress_rule.http.from_port == 80
    error_message = "The EC2 and HTTP ingress must match the lab configuration."
  }
}

run "apply_with_ssh" {
  command = apply

  variables {
    ssh_cidr = "192.0.2.10/32"
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.ssh[0].cidr_ipv4 == "192.0.2.10/32"
    error_message = "SSH must use the supplied IPv4 CIDR."
  }

  assert {
    condition     = output.site_url == "http://192.0.2.6/"
    error_message = "The site URL must use the instance IP."
  }
}

run "plan_again" {
  command = plan

  variables {
    ssh_cidr = "192.0.2.10/32"
  }

  assert {
    condition     = output.public_ip == "192.0.2.6"
    error_message = "The second plan must retain the IP recorded in the test state."
  }
}

run "reject_unrestricted_ssh" {
  command = plan

  variables {
    ssh_cidr = "192.0.2.10/0"
  }

  expect_failures = [var.ssh_cidr]
}
