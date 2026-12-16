#!/bin/bash

set -Eeuo pipefail

# ==========================================
# Ubuntu EC2 - Git and Jenkins Installation
# ==========================================

LOG_FILE="/var/log/jenkins-install.log"
KEYRING="/etc/apt/keyrings/jenkins-keyring.asc"
REPO_FILE="/etc/apt/sources.list.d/jenkins.list"
PASSWORD_FILE="/var/lib/jenkins/secrets/initialAdminPassword"

# Ensure script runs as root
if [[ "$EUID" -ne 0 ]]; then
    echo "Please run: sudo bash install_jenkins.sh"
    exit 1
fi

# Log output to file and terminal
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=========================================="
echo "Starting Git and Jenkins installation"
echo "=========================================="

# 1. Update Ubuntu packages
echo "[1/7] Updating package lists..."
apt-get update

# 2. Install Git and prerequisites
echo "[2/7] Installing Git and prerequisites..."
export DEBIAN_FRONTEND=noninteractive

apt-get install -y \
    git \
    curl \
    ca-certificates \
    fontconfig

# 3. Install Java 21
echo "[3/7] Installing OpenJDK 21..."
apt-get install -y openjdk-21-jdk

# Verify Git and Java
echo "Git version:"
git --version

echo "Java version:"
java -version

# 4. Configure Jenkins signing key
echo "[4/7] Configuring Jenkins signing key..."
install -d -m 0755 /etc/apt/keyrings

curl -fsSL \
    https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
    -o "$KEYRING"

chmod 0644 "$KEYRING"

# 5. Configure Jenkins LTS repository
echo "[5/7] Configuring Jenkins repository..."

echo "deb [signed-by=${KEYRING}] https://pkg.jenkins.io/debian-stable binary/" \
    > "$REPO_FILE"

apt-get update

# 6. Install and start Jenkins
echo "[6/7] Installing Jenkins..."
apt-get install -y jenkins

echo "Enabling and starting Jenkins..."
systemctl enable --now jenkins

# Verify Jenkins service
if systemctl is-active --quiet jenkins; then
    echo "SUCCESS: Jenkins is running."
else
    systemctl status jenkins --no-pager || true
    echo "ERROR: Jenkins failed to start."
    journalctl -u jenkins -n 50 --no-pager || true
    exit 1
fi

# 7. Verify installation and retrieve password
echo "[7/7] Verifying installation..."

echo
echo "Git:"
git --version

echo
echo "Java:"
java -version


sudo apt update -y
sudo apt install -y docker.io
sudo usermod -aG docker $USER
sudo usermod -aG docker jenkins

echo "Docker installed"


sudo chmod 777 /var/run/docker.sock
sudo systemctl enable docker
sudo systemctl start docker

echo "docker started"

sudo apt-get update && sudo apt-get install -y docker-compose-v2
sudo usermod -aG docker jenkins

echo "docker compose installed"

echo
echo "Jenkins service:"
systemctl is-active jenkins

echo
echo "Waiting for Jenkins initial password..."

PASSWORD=""
for attempt in $(seq 1 30); do
    if [[ -s "$PASSWORD_FILE" ]]; then
        PASSWORD=$(cat "$PASSWORD_FILE")
        break
    fi
    sleep 2
done

echo
echo "=========================================="

if [[ -n "$PASSWORD" ]]; then
    echo "INSTALLATION SUCCESSFUL"
    echo
    echo "Jenkins initial administrator password:"
    printf '%s\n' "$PASSWORD"
else
    echo "Git and Jenkins installation completed."
    echo "WARNING: Initial password is not available yet."
    echo "Retrieve it later using:"
    echo "sudo cat $PASSWORD_FILE"
    echo
    echo "Check logs with:"
    echo "sudo journalctl -u jenkins -n 100 --no-pager"
fi

echo
echo "Installation log: $LOG_FILE"
echo "Jenkins URL: http://YOUR_EC2_PUBLIC_IP:8080"
echo "=========================================="
