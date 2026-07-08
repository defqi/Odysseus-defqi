#!/bin/bash
set -e

echo "=== Odysseus VPS Deployment Script ==="
echo "Target: 157.15.40.86:5220"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root (sudo ./deploy-vps.sh)"
    exit 1
fi

# Update system
echo "[1/6] Updating system..."
apt update && apt upgrade -y

# Install Docker if not present
if ! command -v docker &> /dev/null; then
    echo "[2/6] Installing Docker..."
    apt install -y docker.io docker-compose git
    systemctl enable --now docker
else
    echo "[2/6] Docker already installed"
fi

# Clone or update repository
echo "[3/6] Setting up Odysseus..."
if [ -d "/opt/odysseus" ]; then
    echo "Repository exists, pulling latest..."
    cd /opt/odysseus
    git pull
else
    echo "Cloning repository..."
    git clone https://github.com/pewdiepie-archdaemon/odysseus.git /opt/odysseus
    cd /opt/odysseus
fi

# Setup environment
echo "[4/6] Configuring environment..."
if [ ! -f .env ]; then
    cp .env.vps .env
    echo "Created .env from .env.vps"
    echo "IMPORTANT: Edit .env and set YOUR admin password!"
    echo "Run: nano /opt/odysseus/.env"
else
    echo ".env already exists, skipping"
fi

# Configure firewall
echo "[5/6] Configuring firewall..."
ufw allow 5220/tcp
ufw allow 22/tcp
ufw --force enable
echo "Firewall configured: port 5220 and 22 opened"

# Build and start
echo "[6/6] Building and starting Odysseus..."
docker compose up -d --build

echo ""
echo "=== Deployment Complete ==="
echo "Access Odysseus at: http://157.15.40.86:5220"
echo "Check logs: docker compose logs -f odysseus"
echo ""
