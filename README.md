# RapidDeploy – Automated CI/CD Pipeline

RapidDeploy is a containerized Python Flask application with an automated CI pipeline built using GitHub Actions. It uses Docker Compose to run the application behind an Nginx reverse proxy and Terraform to provision AWS infrastructure.

The project demonstrates application containerization, automated testing, CI workflows, Infrastructure as Code, and cloud deployment.

## Architecture

### CI/CD Pipeline

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[GitHub Actions]
    C --> D[Terraform Validation]
    C --> E[Python Tests]
    C --> F[Docker Build]
    D --> G[CI Result]
    E --> G
    F --> G
```

### Application Deployment Architecture

```mermaid
flowchart TD
    A[Client / Browser] --> B[AWS EC2 Instance]
    B --> C[Nginx Reverse Proxy]
    C --> D[Flask Application]
    D --> E[Gunicorn Server]
    F[Docker Compose] --> C
    F --> D
```

### AWS Infrastructure

```mermaid
flowchart TD
    A[Terraform] --> B[AWS EC2]
    B --> C[Security Group]
    B --> D[IAM Instance Profile]
    D --> E[AWS Systems Manager]
    B --> F[Docker]
    F --> G[Nginx Container]
    F --> H[Flask Application Container]
```

## Technology Stack

| Technology          | Purpose                                 |
| ------------------- | --------------------------------------- |
| Python / Flask      | Backend application                     |
| Gunicorn            | Python application server               |
| Docker              | Application containerization            |
| Docker Compose      | Multi-container orchestration           |
| Nginx               | Reverse proxy                           |
| GitHub Actions      | Continuous Integration                  |
| Terraform           | Infrastructure as Code                  |
| AWS EC2             | Cloud hosting                           |
| AWS IAM             | Instance permissions and access control |
| AWS Systems Manager | Secure EC2 access                       |
| Ubuntu              | Server operating system                 |

## Features

- Flask application with REST-style endpoints.
- Dedicated health-check endpoint.
- Dockerized application running with a non-root user.
- Nginx reverse proxy.
- Docker Compose development and production configurations.
- Automated Python tests using pytest.
- GitHub Actions CI pipeline.
- Terraform infrastructure configuration.
- Automated EC2 initialization using a user-data script.
- AWS Systems Manager Session Manager access without inbound SSH.
- AWS cloud deployment and endpoint verification.

## Application Endpoints

| Endpoint    | Description                 |
| ----------- | --------------------------- |
| `/`         | Application welcome message |
| `/health`   | Application health status   |
| `/api/info` | Application information     |

## Live AWS Deployment

\<details> \<summary>Deployment information\</summary>

RapidDeploy has been successfully deployed on an AWS EC2 instance using Terraform.

| Configuration               | Value                               |
| --------------------------- | ----------------------------------- |
| Cloud provider              | AWS                                 |
| Compute service             | EC2                                 |
| Instance type               | t3.micro                            |
| Operating system            | Ubuntu 24.04 LTS                    |
| AWS region                  | ap-southeast-2 (Sydney)             |
| Container runtime           | Docker                              |
| Reverse proxy               | Nginx                               |
| Infrastructure provisioning | Terraform                           |
| Instance access             | AWS Systems Manager Session Manager |

**Live application:** [http://16.179.146.37](http://16.179.146.37)

The public IP is temporary and may change if the instance is stopped and started or replaced.

### Verified endpoints

| Endpoint    | HTTP status | Result                       |
| ----------- | ----------- | ---------------------------- |
| `/`         | 200 OK      | Application welcome response |
| `/health`   | 200 OK      | `{"status":"healthy"}`       |
| `/api/info` | 200 OK      | Application information      |

The application was built and started automatically through the EC2 user-data bootstrap script.

\</details>

## Run Locally

### 1. Clone the repository

```bash
git clone https://github.com/suraj-cloud-07/RapidDeploy.git
cd RapidDeploy
```

### 2. Create and activate a virtual environment

```bash
python3 -m venv venv
source venv/bin/activate
```

### 3. Install dependencies

```bash
python -m pip install -r requirements-dev.txt
```

### 4. Run automated tests

```bash
python -m pytest -v
```

### 5. Build the Docker image

```bash
docker build -t rapiddeploy:ci .
```

### 6. Start the development deployment

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml up -d
```

Access the application at:

`http://localhost:8080`

### 7. Stop the development deployment

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml down
```

## CI Pipeline

The GitHub Actions workflow runs on pushes and pull requests targeting the `main` branch.

### Pipeline stages

1. Checkout source code.
2. Initialize Terraform without configuring a remote backend.
3. Check Terraform formatting.
4. Validate Terraform configuration.
5. Install Python dependencies.
6. Execute automated tests.
7. Compile Python source files.
8. Build the Docker image.

The workflow verifies the application and infrastructure configuration before changes are merged.

**Note:** AWS infrastructure deployment is performed separately using Terraform. The GitHub Actions workflow does not automatically deploy AWS resources.

## Terraform Infrastructure

Terraform configuration is maintained in the `terraform/` directory.

It defines:

- AWS provider configuration.
- Ubuntu AMI data source.
- Default VPC and subnet lookup.
- EC2 instance configuration.
- Security group rules for HTTP access.
- IAM role and instance profile.
- AWS-managed `AmazonSSMManagedInstanceCore` policy attachment.
- Encrypted 8 GB gp3 root volume with deletion on instance termination.
- Infrastructure output values.
- EC2 user-data bootstrap script.

### AWS Deployment

The AWS infrastructure was provisioned using Terraform.

The EC2 instance initialization script automatically:

1. Updates Ubuntu packages.
2. Installs Docker, Docker Compose v2, Git, and Snap.
3. Enables and starts Docker.
4. Starts the Snap service.
5. Installs and starts AWS Systems Manager Agent.
6. Clones the RapidDeploy GitHub repository.
7. Builds and starts the production Docker Compose deployment.
8. Checks the application health endpoint.

### Secure EC2 Access

AWS Systems Manager Session Manager is used to access the EC2 instance.

Security measures include:

- No inbound SSH port 22.
- No EC2 SSH key pair required.
- IAM instance profile attached to EC2.
- AWS-managed `AmazonSSMManagedInstanceCore` policy.
- IMDSv2 required for instance metadata access.

## Security Considerations

- Terraform variable files containing private configuration are excluded from Git.
- The example variables file is provided for reference.
- AWS credentials and secrets must never be committed to the repository.
- The application container runs as a non-root user.
- EC2 access is managed through AWS Systems Manager.
- IMDSv2 is required on the EC2 instance.
- Only the required HTTP port is exposed publicly.

## AWS Cost and Cleanup

The AWS deployment uses billable resources. The EC2 instance, attached storage, public IPv4 address, and other applicable services may incur charges.

AWS credits do not guarantee that every resource or charge is covered.

### Cost management

Before deployment or continued use:

- Check AWS Billing and Cost Explorer.
- Review available credits and their eligible services.
- Monitor running EC2 instances and attached storage.
- Keep the demonstration instance running only for the required testing period.

### Cleanup

After completing the demonstration, remove the Terraform-managed infrastructure.

From the Terraform directory:

```bash
terraform destroy
```

Review the destruction plan and confirm before proceeding.

After cleanup:

- Verify that the EC2 instance has been terminated.
- Check that the security group and IAM resources created by Terraform have been removed.
- Check for any remaining billable resources.
- Review AWS Billing and Cost Explorer.

**Important:** Do not leave cloud resources running unnecessarily.

Local Docker development and GitHub Actions CI do not require creating AWS resources.

## Project Status

- [x] Flask application
- [x] Health-check endpoint
- [x] Automated Python tests
- [x] Dockerfile
- [x] Docker Compose configurations
- [x] Nginx reverse proxy
- [x] GitHub Actions CI pipeline
- [x] Terraform configuration and validation
- [x] GitHub repository
- [x] Deployment documentation and screenshots
- [x] AWS EC2 deployment
- [x] Automated EC2 application initialization
- [x] AWS Systems Manager access
- [x] Live endpoint verification
- [ ] Final project walkthrough video
- [ ] AWS infrastructure cleanup after demonstration

## Repository Structure

```text
RapidDeploy/
├── .github/
│   └── workflows/
│       └── ci.yml
├── app/
│   ├── __init__.py
│   └── routes.py
├── docs/
│   ├── screenshots/
│   └── DEPLOYMENT.md
├── nginx/
│   └── default.conf
├── terraform/
│   ├── data.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── provider.tf
│   ├── user_data.sh
│   ├── variables.tf
│   └── terraform.tfvars.example
├── tests/
│   └── test_app.py
├── .dockerignore
├── .gitignore
├── Dockerfile
├── docker-compose.yml
├── docker-compose.dev.yml
├── docker-compose.prod.yml
├── requirements.txt
├── requirements-dev.txt
├── wsgi.py
└── README.md
```

## Author

Developed as a hands-on Cloud and DevOps portfolio project.

**GitHub:** [https://github.com/suraj-cloud-07/RapidDeploy](https://github.com/suraj-cloud-07/RapidDeploy)
