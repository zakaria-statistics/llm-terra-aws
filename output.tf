
output "instance_public_ip" {
  value = aws_eip.openwebui.public_ip
}
