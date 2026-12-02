variable "aws_region" {
  description = "AWS region where RapidDeploy infrastructure will be deployed"
  type        = string
  default     = "ap-southeast-2"
}

variable "instance_type" {
  description = "EC2 instance type for RapidDeploy"
  type        = string
  default     = "t3.micro"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "RapidDeploy"
}
