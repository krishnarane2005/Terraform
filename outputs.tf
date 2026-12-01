output "public_server_ip" {
  description = "Elastic IP address assigned to the production server."
  value       = aws_eip.terrEip.public_ip
}

output "private_server_ips" {
  description = "Private IP addresses of the development servers."
  value = {
    dev_server_1 = aws_instance.dev-server-1.private_ip
    dev_server_2 = aws_instance.dev-server-2.private_ip
  }
}
