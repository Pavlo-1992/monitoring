#!/bin/bash
set -e

apt update 
apt install -y docker.io docker-compose
usermod -aG docker ubuntu
systemctl enable --now docker

mkdir -p /opt/monitoring

cat <<EOT > /opt/monitoring/docker-compose.yml
${docker_compose}
EOT

cat <<EOT > /opt/monitoring/prometheus.yml
${prometheus_yml}
EOT

cat <<EOT > /opt/monitoring/alertmanager.yml
${alertmanager_yml}
EOT

cat <<'EOT' > /opt/monitoring/alert.yml
${alert_yml}
EOT

chown -R ubuntu:ubuntu /opt/monitoring
