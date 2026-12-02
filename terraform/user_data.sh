
#!/bin/bash
set -Eeuo pipefail

# Log all user-data output
exec > >(tee -a /var/log/rapiddeploy-user-data.log) 2>&1

echo "Starting RapidDeploy EC2 initialization..."

# Update system packages and install dependencies
apt-get update -y
apt-get install -y docker.io docker-compose-v2 git snapd curl

# Enable and start Docker
systemctl enable docker
systemctl start docker

# Ensure Snap service is ready
systemctl enable --now snapd.socket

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

# Install and start AWS Systems Manager Agent
if ! snap list amazon-ssm-agent >/dev/null 2>&1; then
    snap install amazon-ssm-agent --classic
fi

snap start amazon-ssm-agent

echo "Docker and SSM Agent are ready."

# Clone or update RapidDeploy
if [ -d /opt/RapidDeploy/.git ]; then
    echo "Existing repository found. Updating..."
    git -C /opt/RapidDeploy pull --ff-only
elif [ ! -e /opt/RapidDeploy ]; then
    git clone https://github.com/suraj-cloud-07/RapidDeploy.git /opt/RapidDeploy
else
    echo "ERROR: /opt/RapidDeploy exists but is not a Git repository."
    exit 1
fi

cd /opt/RapidDeploy

# Build and start the production deployment
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build

# Wait for the application health endpoint
echo "Waiting for RapidDeploy health check..."

for attempt in {1..30}; do
    if curl --fail --silent http://127.0.0.1/health >/dev/null; then
        echo "RapidDeploy health check passed."
        echo "RapidDeploy initialization completed successfully."
        exit 0
    fi
    sleep 10
done

echo "ERROR: RapidDeploy did not become healthy within 5 minutes."
docker compose -f docker-compose.yml -f docker-compose.prod.yml ps
docker compose -f docker-compose.yml -f docker-compose.prod.yml logs --tail=100
exit 1
