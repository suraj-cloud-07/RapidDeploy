# RapidDeploy – Deployment Guide

This guide explains how to configure, run, verify, troubleshoot, and deploy RapidDeploy locally and on AWS using Docker Compose and Terraform.

RapidDeploy is a containerized Python Flask application deployed behind an Nginx reverse proxy. Terraform provisions the AWS infrastructure, while an EC2 user-data script automates application deployment.

## Prerequisites

Make sure the following tools are installed:

| Tool | Purpose |
|---|---|
| Git | Clone the project repository |
| Python 3.14+ | Run the application and tests |
| Docker | Build and run containers |
| Docker Compose v2 | Manage application services |
| Terraform | Provision AWS infrastructure |
| AWS CLI | Interact with AWS services |
| Linux / Ubuntu | Development environment |

Verify your installations:

```bash
git --version
python3 --version
docker --version
docker compose version
terraform --version
aws --version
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

Expected result:

```text
3 passed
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

Check container status:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml ps
```

Inspect application logs:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml logs -f
```

The development application will be available at:

```text
http://localhost:8080
```

### Verify the application

Test the homepage:

```bash
curl http://localhost:8080/
```

Test the health endpoint:

```bash
curl http://localhost:8080/health
```

Test the application information endpoint:

```bash
curl http://localhost:8080/api/info
```

### Stop the application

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

Identify the process using the port:

```bash
sudo lsof -i :8080
```

Stop the conflicting application safely or change the development port in `docker-compose.dev.yml`.

### Application container is unhealthy

Check container status:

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

- AWS provider and deployment region.
- Latest Ubuntu 24.04 LTS AMI lookup.
- Default VPC and selected subnet lookup.
- EC2 security group with public HTTP access.
- EC2 instance using the configured instance type.
- Encrypted 8 GB gp3 root EBS volume.
- Root volume configured for deletion on instance termination.
- IAM role for EC2 Systems Manager access.
- AWS-managed `AmazonSSMManagedInstanceCore` policy attachment.
- IAM instance profile associated with EC2.
- User-data script for Docker installation, SSM Agent setup, and application deployment.
- Infrastructure outputs.

### Configure Terraform Variables

Navigate to the Terraform directory:

```bash
cd terraform
```

Create your private variable file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and configure:

- AWS region.
- EC2 instance type.
- Project name.

Never commit `terraform.tfvars`, Terraform state files, AWS credentials, or other secrets to GitHub.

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

Review the plan carefully before deployment.

**AWS permissions note:** Terraform requires sufficient permissions for the EC2 and IAM operations defined in the configuration. The Ubuntu AMI lookup also requires `ec2:DescribeImages`. IAM role creation, policy attachment, instance-profile management, and EC2 operations may require additional permissions.

If access is denied, resolve the restrictions through the authorized AWS account or lab administrator. Do not bypass lab restrictions or grant yourself unauthorized permissions.

### Deploy the infrastructure

Only after reviewing the plan and confirming the expected resources:

```bash
terraform apply
```

Review the plan presented by Terraform and explicitly approve the operation when prompted.

### Automated EC2 Setup

The `user_data.sh` script runs during EC2 initialization. It:

1. Updates Ubuntu packages.
2. Installs Docker, Docker Compose v2, Git, Snap, and supporting tools.
3. Enables and starts Docker.
4. Starts the Snap service and checks its readiness.
5. Installs AWS Systems Manager Agent if it is not already installed.
6. Starts the SSM Agent.
7. Clones the RapidDeploy GitHub repository.
8. Builds the application Docker image.
9. Starts the production Docker Compose deployment.
10. Checks the application health endpoint.
11. Reports initialization success or failure.

Initialization output is written to:

```text
/var/log/rapiddeploy-user-data.log
```

If deployment fails, inspect the user-data log through an SSM session:

```bash
sudo tail -n 100 /var/log/rapiddeploy-user-data.log
```

### Secure EC2 Access with AWS Systems Manager Session Manager

RapidDeploy uses AWS Systems Manager Session Manager instead of SSH.

The configuration:

- Does not open inbound SSH port 22.
- Does not require an EC2 SSH key pair.
- Attaches an IAM instance profile to EC2.
- Uses the AWS-managed `AmazonSSMManagedInstanceCore` policy.
- Requires the SSM Agent to be installed and running.

To connect:

1. Open the AWS Management Console.
2. Navigate to Systems Manager.
3. Open Session Manager.
4. Select Start session.
5. Select the registered RapidDeploy EC2 instance.
6. Start the session.

The instance must appear as a managed and online node in Systems Manager.

The IAM identity starting the session must also have the appropriate Session Manager permissions.

**Network requirement:** The EC2 instance needs outbound HTTPS connectivity on port 443 to the Systems Manager endpoints. This can be provided through internet connectivity or suitable VPC endpoints.

## 5. AWS Deployment – Verified Configuration

The following information describes the RapidDeploy AWS deployment completed and tested on 2 December 2026.

### Deployment Configuration

| Configuration | Deployed value |
|---|---|
| Cloud provider | Amazon Web Services |
| AWS region | `ap-southeast-2` |
| Availability Zone | `ap-southeast-2a` |
| Operating system | Ubuntu 24.04 LTS |
| EC2 instance type | `t3.micro` |
| EC2 instance ID | `i-0ff7e2d2b29244886` |
| Public IP | `16.179.146.37` |
| Security group | `sg-08dde0c99329f3579` |
| Root storage | 8 GB gp3, encrypted |
| Application server | Gunicorn |
| Reverse proxy | Nginx |
| Container orchestration | Docker Compose |
| Remote administration | AWS Systems Manager |

### Application URLs

The deployed application is accessible through the EC2 public IP:

| Endpoint | URL | Purpose |
|---|---|---|
| Homepage | `http://16.179.146.37/` | Application welcome response |
| Health check | `http://16.179.146.37/health` | Application health status |
| API information | `http://16.179.146.37/api/info` | Application and technology information |

### Deployment Verification

All three endpoints were successfully tested using `curl`.

**Homepage test:**

```bash
curl -i http://16.179.146.37/
```

Expected response:

```json
{
  "message": "Welcome to RapidDeploy!",
  "project": "Automated CI/CD Pipeline",
  "status": "running"
}
```

**Health check:**

```bash
curl -i http://16.179.146.37/health
```

Expected response:

```json
{
  "status": "healthy"
}
```

**API information:**

```bash
curl -i http://16.179.146.37/api/info
```

Expected response:

```json
{
  "application": "RapidDeploy",
  "environment": "Development",
  "technology": "Python Flask",
  "version": "1.0.0"
}
```

The tested endpoints returned:

```text
HTTP/1.1 200 OK
Server: nginx/1.31.10
```

The SSM Agent was also verified as online.

These tests confirm that the deployed application was reachable through the public EC2 address and that Nginx successfully forwarded requests to the application.

**Note:** The API currently reports `Development` as its environment value. This is the application's reported configuration, not a claim that the infrastructure is a development-only AWS environment.

## 6. AWS Monitoring and Troubleshooting

### Check EC2 instance state

```bash
aws ec2 describe-instances \
  --instance-ids i-0ff7e2d2b29244886 \
  --region ap-southeast-2 \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PublicIpAddress,InstanceType]' \
  --output table
```

### Check EC2 status checks

```bash
aws ec2 describe-instance-status \
  --instance-ids i-0ff7e2d2b29244886 \
  --region ap-southeast-2 \
  --include-all-instances \
  --output table
```

### Check SSM registration

```bash
aws ssm describe-instance-information \
  --region ap-southeast-2 \
  --query 'InstanceInformationList[*].[InstanceId,PingStatus,AgentVersion]' \
  --output table
```

### Test public application connectivity

```bash
curl -i --max-time 15 http://16.179.146.37/health
```

### Inspect containers through SSM

After opening an SSM session:

```bash
cd /opt/RapidDeploy
```

Check running containers:

```bash
sudo docker compose \
  -f docker-compose.yml \
  -f docker-compose.prod.yml ps
```

Inspect application logs:

```bash
sudo docker compose \
  -f docker-compose.yml \
  -f docker-compose.prod.yml logs app
```

Inspect Nginx logs:

```bash
sudo docker compose \
  -f docker-compose.yml \
  -f docker-compose.prod.yml logs nginx
```

Inspect user-data initialization logs:

```bash
sudo tail -n 100 /var/log/rapiddeploy-user-data.log
```

### Common AWS Deployment Issues

**HTTP endpoint is unavailable**

Check:

- EC2 instance state.
- EC2 system and instance status checks.
- Security group inbound HTTP rule on TCP port 80.
- Docker container status.
- Nginx logs.
- Flask/Gunicorn application logs.

**SSM instance is offline**

Check:

- IAM instance profile attachment.
- `AmazonSSMManagedInstanceCore` policy.
- SSM Agent service status.
- Outbound HTTPS connectivity.
- Systems Manager endpoint connectivity.

**Docker containers are not running**

Inspect:

```bash
sudo docker ps -a
```

Then inspect container logs:

```bash
sudo docker logs <container-name>
```

Do not terminate or recreate infrastructure just because an application endpoint fails. Diagnose the actual cause first.

## 7. AWS Cost and Safety

AWS resources may incur charges even when the application receives little or no traffic.

The deployment uses:

- One `t3.micro` EC2 instance.
- An 8 GB gp3 EBS root volume.
- A public IPv4 address.
- A security group allowing inbound HTTP on port 80.

The public IP is exposed to the internet. The deployment currently uses HTTP rather than HTTPS, so do not use it to transmit sensitive information.

### Cost-control checklist

Before and during deployment:

- Review AWS Billing and Cost Explorer.
- Check remaining AWS credits and their applicable services.
- Remember that credits do not guarantee every resource charge is covered.
- Monitor EC2, EBS, and public IPv4-related costs.
- Avoid leaving the instance running after the demo period.
- Remove unused infrastructure when finished.

The instance was intended for a short demonstration period of up to 48 hours. Actual charges depend on AWS pricing, usage, and applicable credits.

## 8. Terraform Cleanup

**Important:** Destroying the Terraform-managed infrastructure terminates the EC2 instance and removes the resources managed by this Terraform configuration.

When the demonstration is finished and you are ready to remove the deployment, navigate to the Terraform directory:

```bash
cd ~/RapidDeploy/terraform
```

Review the resources Terraform manages:

```bash
terraform state list
```

Review the destruction plan:

```bash
terraform plan -destroy
```

If the plan contains only the intended RapidDeploy resources and you are ready to remove them:

```bash
terraform destroy
```

Review the plan and explicitly confirm the destruction when prompted.

### Verify AWS Cleanup

After destruction, verify that:

- The RapidDeploy EC2 instance is terminated.
- The RapidDeploy security group has been removed.
- The RapidDeploy IAM instance profile has been removed.
- The RapidDeploy IAM role and its policy attachment have been removed.
- The attached EC2 storage has been deleted as configured.

Check EC2 instance status:

```bash
aws ec2 describe-instances \
  --instance-ids i-0ff7e2d2b29244886 \
  --region ap-southeast-2 \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name]' \
  --output table
```

Finally, review AWS Billing and Cost Explorer for any remaining charges.

Do not delete Terraform state files before completing cleanup. Terraform needs its state to identify and destroy the resources it manages.

## 9. Project Repository

GitHub repository:

https://github.com/suraj-cloud-07/RapidDeploy

The repository includes:

- Flask application source code.
- Automated application tests.
- Dockerfile.
- Docker Compose configurations.
- Nginx reverse proxy configuration.
- GitHub Actions CI workflow.
- Terraform AWS infrastructure configuration.
- EC2 user-data bootstrap script.
- Deployment documentation.
- Application and CI screenshots.
