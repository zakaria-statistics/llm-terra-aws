#!/usr/bin/env bash
# Rendered by Terraform and run once, as root, at first boot.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
exec > >(tee -a /var/log/provision.log) 2>&1

# The public address can arrive after the VM has started.
until curl -fsS -o /dev/null https://download.docker.com; do sleep 5; done

# Docker, from its official repository
apt-get update
apt-get install -y ca-certificates curl gnupg
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
. /etc/os-release
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $VERSION_CODENAME stable" \
  > /etc/apt/sources.list.d/docker.list
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io

# First administrator. Open WebUI reads these values on its first start.
install -m 0600 /dev/null /etc/open-webui.env
cat > /etc/open-webui.env <<'ENV'
WEBUI_ADMIN_EMAIL=${admin_email}
WEBUI_ADMIN_PASSWORD=${admin_password}
ENV

docker run -d --name open-webui --restart always \
  -p 80:8080 \
  --env-file /etc/open-webui.env \
  -v open-webui:/app/backend/data \
  -v ollama:/root/.ollama \
  ghcr.io/open-webui/open-webui:ollama
