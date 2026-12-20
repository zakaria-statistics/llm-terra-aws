output "url" {
  value = "http://${aws_eip.openwebui.public_ip}"
}

output "ssh" {
  value = "ssh ubuntu@${aws_eip.openwebui.public_ip}"
}

output "admin_password" {
  value     = random_password.admin.result
  sensitive = true
}
