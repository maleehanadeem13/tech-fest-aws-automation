output "public_ips" {
  value = aws_instance.techfest_server[*].public_ip
}

output "website_url" {
  value = "http://${aws_lb.web.dns_name}"
}

output "ansible_inventory" {
  value = <<-EOT
    [web]
    %{for ip in aws_instance.techfest_server[*].public_ip~}
    ${ip}
    %{endfor~}

    [web:vars]
    ansible_user=ubuntu
    ansible_ssh_private_key_file=~/.ssh/techfest-key
    ansible_ssh_common_args='-o StrictHostKeyChecking=accept-new'
  EOT
}
