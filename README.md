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
    A[Client / Browser] -->|HTTP| B[Nginx Reverse Proxy]
    B -->|Proxy Request| C[Gunicorn WSGI Server]
    C --> D[Flask Application]
    E[Docker Compose] --> B
    E --> C
    E --> F[Container Health Checks]
```

### CI/CD Pipeline Architecture


```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B -->|Push to main or Pull Request| C[GitHub Actions]
    C --> D[Checkout Repository]

    D --> E[Terraform Validation]
    E --> F[Python Setup and Dependencies]
    F --> G[Pytest Automated Tests]
    G --> H[Python Syntax Check]
    H --> I[Docker Image Build]

    I --> J{All Checks Passed?}
    J -->|Yes| K[CI Pipeline Successful]
    J -->|No| L[CI Pipeline Failed]
```


### AWS Infrastructure Architecture

```mermaid
flowchart TD
    A[Terraform] --> B[AWS Infrastructure]

    B --> C[EC2 Instance - Ubuntu 24.04]
    B --> D[Security Group]
    B --> E[IAM Role and Instance Profile]

    F[Client / Browser] -->|HTTP Port 80| D
    D --> C

    C --> G[Docker Compose]
    G --> H[Nginx Container]
    G --> I[Application Container - Gunicorn]

    H -->|Reverse Proxy| I
    I --> J[Flask Application]

    E --> K[AWS Systems Manager Permissions]
    L[Administrator] -->|Secure Session| M[AWS Systems Manager]
    M --> N[SSM Agent on EC2]
    K --> N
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

RapidDeploy uses GitHub Actions to automatically validate the application, infrastructure configuration, and Docker build.

The workflow is triggered by:
- Pushes to the `main` branch.
- Pull requests targeting the `main` branch.

### CI Workflow Stages

1. Checks out the GitHub repository.
2. Sets up Terraform.
3. Initializes Terraform with the backend disabled.
4. Checks Terraform formatting.
5. Validates Terraform configuration.
6. Sets up Python 3.14.
7. Installs project dependencies.
8. Runs automated tests using Pytest.
9. Checks Python syntax using `compileall`.
10. Builds the Docker image.

All stages run in the `test` job on an Ubuntu GitHub-hosted runner.

**Deployment:** AWS infrastructure provisioning and application deployment are performed separately using Terraform and EC2 user data. The GitHub Actions workflow currently does not automatically deploy to AWS.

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


### AWS EC2 Instance

The RapidDeploy application was deployed on an AWS EC2 instance.

![AWS EC2 Instance](docs/screenshots/aws/01-ec2-instance.png)

### Docker Containers on AWS

The production application runs using Docker Compose with separate Nginx and Flask application containers.

![Docker Containers](docs/screenshots/aws/02-docker-containers.png)

### Production Health Check

The production health endpoint returned HTTP 200 OK.

![Production Health Check](docs/screenshots/aws/03-production-health.png)

### Production API Response

The production API successfully returned application information.

![Production API](docs/screenshots/aws/04-production-api.png)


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
