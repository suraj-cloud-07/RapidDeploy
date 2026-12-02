# RapidDeploy – Automated CI/CD Pipeline

A containerized Python Flask application with an automated CI/CD pipeline, Nginx reverse proxy, and AWS EC2 deployment provisioned using Terraform.

RapidDeploy demonstrates how developers can automate application testing, containerization, infrastructure provisioning, and deployment using modern DevOps tools.

## Project Overview

RapidDeploy automates the deployment workflow from source code to a running application.

The project combines:
- Python and Flask for the application.
- Docker for application containerization.
- Docker Compose for multi-container orchestration.
- Nginx as a reverse proxy.
- GitHub Actions for continuous integration.
- Terraform for AWS infrastructure provisioning.
- AWS EC2 and Systems Manager for cloud deployment and instance management.

## Architecture

### Application Deployment Architecture

```mermaid
flowchart TD
    A[Client / Browser] --> B[Nginx Reverse Proxy]
    B --> C[Flask Application]
    C --> D[Gunicorn WSGI Server]
    E[Docker Compose] --> B
    E --> C
```

### CI/CD Pipeline Architecture

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[GitHub Actions]
    C --> D[Terraform Validation]
    C --> E[Python Checks and Tests]
    C --> F[Docker Image Build]
    D --> G[CI Result]
    E --> G
    F --> G
```

### AWS Infrastructure Architecture

```mermaid
flowchart TD
    A[Terraform] --> B[AWS Infrastructure]
    B --> C[EC2 Instance]
    B --> D[Security Group]
    B --> E[IAM Role and Instance Profile]
    C --> F[Docker and Docker Compose]
    F --> G[Nginx Container]
    G --> H[Flask Application Container]
    E --> I[AWS Systems Manager]
    J[Client / Browser] -->|HTTP Port 80| D
    D --> G
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.14 | Application development |
| Flask | Web application framework |
| Gunicorn | WSGI application server |
| Docker | Containerization |
| Docker Compose | Container orchestration |
| Nginx | Reverse proxy |
| Git and GitHub | Version control and source code hosting |
| GitHub Actions | CI automation |
| Terraform | Infrastructure as Code |
| AWS EC2 | Cloud compute |
| AWS IAM | Instance permissions and access control |
| AWS Systems Manager | Secure instance management |
| Ubuntu 24.04 | EC2 operating system |

## Application Features

- Flask application with three HTTP endpoints.
- JSON responses from application routes.
- Dedicated health-check endpoint.
- Gunicorn production application server.
- Dockerized application running as a non-root user.
- Nginx reverse proxy.
- Docker Compose service orchestration.
- Application health checks.
- Automated Python testing.
- GitHub Actions CI workflow.
- Terraform-managed AWS infrastructure.
- AWS Systems Manager access without opening SSH port 22.

## Application Endpoints

| Endpoint | Description | Expected Status |
|---|---|---|
| `/` | Application welcome response | HTTP 200 |
| `/health` | Application health check | HTTP 200 |
| `/api/info` | Application and technology information | HTTP 200 |

Example health-check response:

```json
{
  "status": "healthy"
}
```

Example welcome response:

```json
{
  "message": "Welcome to RapidDeploy!",
  "project": "Automated CI/CD Pipeline",
  "status": "running"
}
```

## CI/CD Pipeline

The project uses GitHub Actions to automatically validate the application and infrastructure configuration.

The CI workflow performs the following steps:

1. Checks out the repository.
2. Sets up Terraform.
3. Checks Terraform formatting.
4. Initializes Terraform with the backend disabled.
5. Validates Terraform configuration.
6. Sets up Python 3.14.
7. Installs project development dependencies.
8. Compiles Python source files.
9. Checks installed Python dependencies.
10. Runs automated tests using Pytest.
11. Builds the Docker image.

The workflow also contains a deployment job that depends on the test job and runs on pushes to the `main` branch.

**CI verification:** The GitHub Actions workflow completed successfully during project validation.

## AWS Deployment

RapidDeploy was successfully deployed to AWS using Terraform.

### Infrastructure Provisioned

| Resource | Configuration |
|---|---|
| Cloud provider | AWS |
| Region | Asia Pacific (Sydney) – `ap-southeast-2` |
| Compute | EC2 |
| Instance type | `t3.micro` |
| Operating system | Ubuntu 24.04 LTS |
| Root storage | 8 GB gp3, encrypted |
| Network security | HTTP on port 80 |
| Instance management | AWS Systems Manager |
| Container runtime | Docker |
| Application proxy | Nginx |

### Automated Deployment

Terraform provisions the infrastructure and passes a user-data script to the EC2 instance.

The bootstrap script:

1. Installs Docker and required packages.
2. Configures Docker services.
3. Installs and starts AWS Systems Manager Agent.
4. Clones the RapidDeploy repository.
5. Builds the application image.
6. Starts the production Docker Compose services.
7. Waits for the application health check to pass.

The initialization log is stored at:

```text
/var/log/rapiddeploy-user-data.log
```

### Secure Instance Management

The EC2 instance uses AWS Systems Manager Session Manager.

- No inbound SSH port 22 is required.
- No SSH key pair is required.
- An IAM instance profile provides the required SSM permissions.
- The AWS-managed `AmazonSSMManagedInstanceCore` policy is attached to the EC2 role.

### Live Deployment Verification

The deployed application was tested using HTTP requests against all three endpoints.

| Endpoint | Result |
|---|---|
| `/` | HTTP 200 OK |
| `/health` | HTTP 200 OK |
| `/api/info` | HTTP 200 OK |

The Nginx reverse proxy successfully served the application responses.

**Note:** The AWS deployment was a temporary demonstration environment. Check the AWS account before expecting the endpoint to remain available.

## Screenshots

### Application Homepage

![RapidDeploy Homepage](docs/screenshots/01-homepage.png)

### Application Health Check

![RapidDeploy Health Check](docs/screenshots/02-health-check.png)

### Application API Information

![RapidDeploy API Information](docs/screenshots/03-api-info.png)

### GitHub Actions CI Success

![GitHub Actions CI Success](docs/screenshots/04-github-actions-success.png)

## Local Setup

### Prerequisites

- Git
- Python 3.14+
- Docker
- Docker Compose v2
- Terraform
- Ubuntu or another Linux environment

### Clone the Repository

```bash
git clone https://github.com/suraj-cloud-07/RapidDeploy.git
cd RapidDeploy
```

### Install Dependencies and Run Tests

```bash
python3 -m venv venv
source venv/bin/activate

python -m pip install -r requirements-dev.txt
python -m pytest -v
```

### Run with Docker Compose

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml up -d
```

Open the application:

```text
http://localhost:8080
```

Stop the containers:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml down
```

For complete local and AWS deployment instructions, see [Deployment Guide](docs/DEPLOYMENT.md).

## Terraform Infrastructure Management

Terraform configuration is available in the `terraform/` directory.

Initialize Terraform:

```bash
cd terraform
terraform init
```

Format and validate:

```bash
terraform fmt -check -recursive
terraform validate
```

Review infrastructure changes:

```bash
terraform plan
```

Deploy only after reviewing and approving the plan:

```bash
terraform apply
```

View deployment outputs:

```bash
terraform output
```

**Important:** AWS resources may incur charges. Review the estimated costs and AWS billing before deployment.

## AWS Cost Management and Cleanup

This project uses AWS resources that may generate charges, including EC2 compute, EBS storage, and public IPv4 addresses.

To remove Terraform-managed infrastructure when the demonstration is complete:

```bash
cd terraform
terraform plan -destroy
terraform destroy
```

Review the proposed destruction carefully and confirm only when ready.

After cleanup, verify that the EC2 instance, security group, IAM instance profile, and other project resources have been removed. Check AWS Billing and Cost Explorer for any remaining charges.

Never commit AWS credentials, `terraform.tfvars`, or Terraform state files to GitHub.

## Project Structure

```text
RapidDeploy/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── app/
│   ├── __init__.py
│   └── routes.py
│
├── docs/
│   ├── screenshots/
│   │   ├── 01-homepage.png
│   │   ├── 02-health-check.png
│   │   ├── 03-api-info.png
│   │   └── 04-github-actions-success.png
│   └── DEPLOYMENT.md
│
├── nginx/
│   └── default.conf
│
├── terraform/
│   ├── data.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── provider.tf
│   ├── user_data.sh
│   ├── variables.tf
│   └── terraform.tfvars.example
│
├── tests/
│   └── test_app.py
│
├── Dockerfile
├── docker-compose.yml
├── docker-compose.dev.yml
├── docker-compose.prod.yml
├── requirements.txt
├── requirements-dev.txt
├── wsgi.py
├── .dockerignore
├── .gitignore
└── README.md
```

## Key Learning Outcomes

Through RapidDeploy, I gained practical experience with:

- Building and testing Python Flask applications.
- Containerizing applications with Docker.
- Managing multi-container applications using Docker Compose.
- Configuring Nginx as a reverse proxy.
- Automating CI workflows using GitHub Actions.
- Validating infrastructure using Terraform.
- Provisioning AWS EC2 and IAM resources.
- Configuring secure EC2 management through AWS Systems Manager.
- Automating application deployment using EC2 user data.
- Troubleshooting deployment and infrastructure permission issues.
- Documenting infrastructure, deployment, and cleanup procedures.

## Future Improvements

- Add HTTPS using an SSL/TLS certificate.
- Configure a custom domain.
- Add automated deployment after successful CI validation.
- Introduce monitoring and centralized logging.
- Add application metrics and alerting.
- Implement a Terraform remote backend with state locking.

## Author

**Suraj Barla**

GitHub: [suraj-cloud-07](https://github.com/suraj-cloud-07)

Project Repository: [RapidDeploy – Automated CI/CD Pipeline](https://github.com/suraj-cloud-07/RapidDeploy)

---

*Built as a hands-on Cloud and DevOps portfolio project to demonstrate application containerization, CI automation, Infrastructure as Code, and AWS deployment.*
