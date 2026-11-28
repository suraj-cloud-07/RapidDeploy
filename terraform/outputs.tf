output "instance_id" {
  description = "ID of the RapidDeploy EC2 instance"
  value       = aws_instance.rapiddeploy.id
}

output "public_ip" {
  description = "Public IP address of the RapidDeploy EC2 instance"
  value       = aws_instance.rapiddeploy.public_ip
}

output "security_group_id" {
  description = "ID of the RapidDeploy security group"
  value       = aws_security_group.rapiddeploy_sg.id
}

output "public_dns" {
  description = "Public DNS name of the RapidDeploy EC2 instance"
  value       = aws_instance.rapiddeploy.public_dns
}
