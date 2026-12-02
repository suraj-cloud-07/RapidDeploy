#!/bin/bash
set -Eeuo pipefail

# Log all user-data output
exec > >(tee -a /var/log/rapiddeploy-user-data.log) 2>&1

echo "Starting RapidDeploy EC2 initialization..."

# Update system packages
apt-get update -y

# Install application dependencies
apt-get install -y docker.io docker-compose-v2 git snapd

# Enable and start Docker
systemctl enable docker
systemctl start docker

# Ensure Snap service is ready
systemctl enable --now snapd.socket

# Wait for Snap to become ready
for attempt in {1..30}; do
    if snap version >/dev/null 2>&1; then
        break
    fi
    sleep 2
done

snap version >/dev/null 2>&1 || {
    echo "ERROR: Snap did not become ready within 60 seconds."
    exit 1
}

# Ensure AWS Systems Manager Agent is installed
if ! snap list amazon-ssm-agent >/dev/null 2>&1; then
    snap install amazon-ssm-agent --classic
fi

# Start SSM Agent
snap start amazon-ssm-agent

echo "Docker and SSM Agent are ready."

# Clone RapidDeploy
cd /opt
git clone https://github.com/suraj-cloud-07/RapidDeploy.git
cd RapidDeploy

# Start the application
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build

echo "RapidDeploy initialization completed."
