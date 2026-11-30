
# RapidDeploy – Deployment Guide

This guide explains how to configure, run, verify, and troubleshoot RapidDeploy locally using Docker Compose and how to prepare its AWS infrastructure using Terraform.

## Prerequisites

Make sure the following tools are installed:

| Tool | Purpose |
|---|---|
| Git | Clone the project repository |
| Python 3.14+ | Run the application and tests |
| Docker | Build and run containers |
| Docker Compose | Manage application services |
| Terraform | Provision AWS infrastructure |
| Linux / Ubuntu | Development environment |

Verify your installations:

```bash
git --version
python3 --version
docker --version
docker compose version
terraform --version
```

## 1. Clone the Repository

Clone the GitHub repository:

```bash
git clone https://github.com/suraj-cloud-07/RapidDeploy.git
cd RapidDeploy
```

Create and activate a Python virtual environment:

```bash
python3 -m venv venv
source venv/bin/activate
```

Install development dependencies:

```bash
python -m pip install -r requirements-dev.txt
```

Run automated tests:

```bash
python -m pytest -v
```

Build the Docker image:

```bash
docker build -t rapiddeploy:latest .
```

## 2. Run with Docker Compose

Start the application and Nginx reverse proxy:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml up -d
```

Check the container status:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml ps
```

Inspect application logs:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml logs -f
```

The application will be available at:

http://localhost:8080

### Stop the Application

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml down
```

## 3. Troubleshooting

### Docker daemon is not running

If Docker commands fail because the Docker daemon is unavailable, open Docker Desktop and make sure its engine is running.

Verify the connection:

```bash
docker info
```

### Port 8080 is already in use

If the application cannot start because port 8080 is occupied, identify the process using the port:

```bash
sudo lsof -i :8080
```

Stop the conflicting application safely or change the development port in `docker-compose.dev.yml`.

### Application container is unhealthy

Check the status of the containers:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml ps
```

Inspect application logs:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml logs app
```

Inspect Nginx logs:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml logs nginx
```

### Verify application health

Open the health endpoint:

```bash
curl http://localhost:8080/health
```

Expected response:

```json
{
  "status": "healthy"
}
```

## 4. AWS Infrastructure Deployment with Terraform

Terraform configuration is located in the `terraform/` directory.

### Infrastructure Components

The Terraform configuration defines:

- AWS provider and region.
- Latest Ubuntu 24.04 LTS AMI lookup.
- EC2 security group.
- EC2 instance using the configured instance type.
- User-data script for automated Docker installation and application deployment.
- Infrastructure outputs.

### Configure Terraform Variables

Navigate to the Terraform directory:

```bash
cd terraform
```

Create your private variable file using the example:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and configure your AWS region, instance type, project name, and SSH allowed CIDR.

Use your own public IP with `/32` for SSH access.

Never commit `terraform.tfvars` or AWS credentials to GitHub.

### Initialize and Validate Terraform

Initialize the Terraform working directory:

```bash
terraform init
```

Check formatting:

```bash
terraform fmt -check -recursive
```

Validate the configuration:

```bash
terraform validate
```

Review the proposed infrastructure changes:

```bash
terraform plan
```

Review the plan carefully before considering deployment.

**AWS permissions note:** Terraform planning requires the AWS identity to have the necessary EC2 permissions, including `ec2:DescribeImages` for the Ubuntu AMI lookup. If access is denied, resolve the IAM permissions before proceeding.

### Automated EC2 Setup

The `user_data.sh` script runs during EC2 initialization. It:

1. Updates Ubuntu packages.
2. Installs Docker, Docker Compose v2, and Git.
3. Enables and starts Docker.
4. Clones the RapidDeploy GitHub repository.
5. Starts the production Docker Compose deployment.

### Terraform Outputs

After a successful deployment, retrieve infrastructure information using:

```bash
terraform output
```

Available outputs include:

- EC2 instance ID.
- Public IP address.
- Security group ID.
- Public DNS name.

### AWS Cost and Safety Warning

EC2 instances, attached storage, and public IPv4 addresses may incur charges.

Before deployment:

- Review AWS billing and remaining credits.
- Confirm IAM permissions.
- Review the Terraform plan.
- Understand the expected resource costs.

**SSH configuration:** The current security group allows SSH traffic, but the EC2 instance does not yet have an SSH key pair configured. Resolve the SSH access configuration before deploying. Alternatively, use an appropriate secure access method such as AWS Systems Manager Session Manager.

Do not run `terraform apply` without explicitly reviewing and approving the deployment.

### Cleanup

Only run this after successfully creating infrastructure with Terraform and when you are ready to remove it:

```bash
terraform destroy
```

Review the destruction plan and confirm it before proceeding.

After cleanup, verify AWS resources in the EC2 console and check Billing and Cost Explorer.
