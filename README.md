# RapidDeploy – Automated CI/CD Pipeline

![Python](https://img.shields.io/badge/Python-3.14-blue)
![Flask](https://img.shields.io/badge/Flask-3.x-black)
![Docker](https://img.shields.io/badge/Docker-Containerized-blue)
![Terraform](https://img.shields.io/badge/Terraform-Infrastructure-purple)
![GitHub Actions](https://img.shields.io/badge/CI-GitHub%20Actions-green)

RapidDeploy is a containerized Python Flask application with an automated CI pipeline built using GitHub Actions. It uses Docker Compose to run the application behind an Nginx reverse proxy and Terraform to define AWS infrastructure.

## Architecture

### CI/CD Pipeline

```mermaid
flowchart TD
    A[Developer] -->|Git Push / Pull Request| B[GitHub Repository]
    B --> C[GitHub Actions]

    C --> D[Terraform Init / Format / Validate]
    C --> E[Python Tests and Syntax Check]
    C --> F[Docker Image Build]

    D --> G[CI Result]
    E --> G
    F --> G
```

### Local Application Deployment

```mermaid
flowchart TD
    A[Client / Browser] --> B[Nginx Reverse Proxy]
    B --> C[Flask Application]
    C --> D[Gunicorn Server]

    E[Docker Compose] -. Manages .-> B
    E -. Manages .-> C
```
## Technology Stack

| Technology | Purpose |
|---|---|
| Python / Flask | Backend application |
| Gunicorn | Python application server |
| Docker | Application containerization |
| Docker Compose | Multi-container orchestration |
| Nginx | Reverse proxy |
| GitHub Actions | Continuous Integration |
| Terraform | Infrastructure as Code |
| AWS EC2 | Planned cloud deployment |

## Features

- Flask application with REST-style endpoints.
- Dedicated health-check endpoint.
- Dockerized application running with a non-root user.
- Nginx reverse proxy.
- Docker Compose development and production configurations.
- Automated Python tests using pytest.
- Terraform infrastructure configuration.
- GitHub Actions CI pipeline.
- Terraform formatting and validation checks.
- Docker image build verification.

## Application Endpoints

| Endpoint | Description |
|---|---|
| `/` | Application welcome message |
| `/health` | Application health status |
| `/api/info` | Application information |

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

Pipeline stages:

1. Checkout source code.
2. Initialize Terraform without configuring a remote backend.
3. Check Terraform formatting.
4. Validate Terraform configuration.
5. Install Python dependencies.
6. Execute automated tests.
7. Compile Python source files.
8. Build the Docker image.

## Terraform Infrastructure

Terraform configuration is maintained in the `terraform/` directory.

It defines:

- AWS provider configuration.
- Ubuntu AMI data source.
- EC2 instance configuration.
- Security group rules.
- Infrastructure output values.
- Configurable deployment variables.

AWS deployment is not part of the current CI workflow. Cloud deployment will be performed separately after the required AWS permissions and cost checks are confirmed.

## Security Considerations

- Terraform variable files containing private configuration are excluded from Git.
- The example variables file is provided for reference.
- SSH access is restricted through a configurable CIDR block.
- The application container runs as a non-root user.
- AWS credentials and secrets must never be committed to the repository.

## AWS Cost and Cleanup

AWS deployment is planned as a separate phase.

Before deployment:
- Review AWS permissions.
- Check available credits and billing.
- Review estimated resource costs.

After testing:
- Destroy Terraform-managed resources.
- Verify that EC2 instances, security groups and any other billable resources have been removed.
- Review AWS Billing and Cost Explorer.

**No AWS resources are created by running the local Docker or GitHub Actions CI workflow.**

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
- [ ] Deployment documentation and screenshots
- [ ] AWS deployment and verification
- [ ] Final project walkthrough video

## Author

Developed as a hands-on Cloud and DevOps portfolio project.
