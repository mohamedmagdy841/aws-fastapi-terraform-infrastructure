#!/bin/bash
set -euxo pipefail

# Install runtime tools; AWS access comes from the instance profile, not user data.
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y awscli curl docker.io python3 snapd
systemctl enable --now docker

if snap list amazon-ssm-agent >/dev/null 2>&1; then
  snap start amazon-ssm-agent
elif systemctl list-unit-files | grep -q '^amazon-ssm-agent.service'; then
  systemctl enable --now amazon-ssm-agent
else
  snap install amazon-ssm-agent --classic
  snap start amazon-ssm-agent
fi

usermod -aG docker ubuntu
install -d -m 0755 /opt/fastapi-web-app
