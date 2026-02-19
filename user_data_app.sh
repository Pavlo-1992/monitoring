#!/bin/bash
set -e

apt update
apt install -y docker.io docker-compose

usermod -aG docker ubuntu
systemctl enable --now docker

cat <<EOT > /opt/docker-compose.yml
${docker_compose}
EOT
      

chown ubuntu:ubuntu /opt/docker-compose.yml
docker-compose -f /opt/docker-compose.yml up -d
