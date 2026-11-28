#!/bin/bash
set -e

# Update system packages
apt-get update -y

# Install Docker and Git
apt-get install -y docker.io docker-compose-v2 git

# Enable Docker
systemctl enable docker
systemctl start docker

# Clone RapidDeploy
cd /opt
git clone https://github.com/suraj-cloud-07/RapidDeploy.git
cd RapidDeploy

# Start the application
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
