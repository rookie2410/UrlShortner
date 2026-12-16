
#!/bin/bash

set -e

echo "===== Updating packages ====="
sudo apt update -y

echo "===== Installing Docker ====="
sudo apt install -y docker.io


echo "===== Adding current user to Docker group ====="
sudo usermod -aG docker "$USER"

echo "===== Adding Jenkins user to Docker group ====="
if id jenkins &>/dev/null; then
    sudo usermod -aG docker jenkins
else
    echo "Jenkins user not found. Skipping."
fi

sudo chmod 777 /var/run/docker.sock

echo "===== Enabling Docker service ====="
sudo systemctl enable docker

echo "===== Starting Docker service ====="
sudo systemctl start docker

echo "docker started"

sudo apt-get update && sudo apt-get install -y docker-compose-v2
sudo usermod -aG docker jenkins


echo "===== Checking Docker status ====="
sudo systemctl status docker --no-pager

echo "===== Docker version ====="
docker --version

echo "===== Docker installation completed ====="
echo "Log out and log back in for Docker group changes to take effect."


sudo apt-get update && sudo apt-get install -y docker-compose-v2
sudo usermod -aG docker jenkins


sudo usermod -aG docker ubuntu
