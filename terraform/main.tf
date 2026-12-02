
# Security Group
resource "aws_security_group" "rapiddeploy_sg" {
  name        = "${var.project_name}-sg"
  description = "Security group for RapidDeploy"

  # Allow public HTTP traffic
  ingress {
    description = "HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound traffic for application and SSM connectivity
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-sg"
    Project = var.project_name
  }
}

# IAM Role for EC2 Systems Manager
resource "aws_iam_role" "rapiddeploy_ssm_role" {
  name = "${var.project_name}-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name    = "${var.project_name}-ssm-role"
    Project = var.project_name
  }
}

# Attach AWS-managed Systems Manager permissions
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.rapiddeploy_ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance Profile
resource "aws_iam_instance_profile" "rapiddeploy_profile" {
  name = "${var.project_name}-instance-profile"
  role = aws_iam_role.rapiddeploy_ssm_role.name
}

# EC2 Instance
resource "aws_instance" "rapiddeploy" {
  ami                         = data.aws_ami.ubuntu.id
  subnet_id                   = data.aws_subnet.default.id
  associate_public_ip_address = true
  instance_type               = var.instance_type
  vpc_security_group_ids      = [aws_security_group.rapiddeploy_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.rapiddeploy_profile.name
  user_data                   = file("${path.module}/user_data.sh")
  depends_on                  = [aws_iam_role_policy_attachment.ssm_core]

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }
  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name    = var.project_name
    Project = var.project_name
  }
}
