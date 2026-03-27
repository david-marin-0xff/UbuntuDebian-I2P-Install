#!/bin/bash
# i2p.sh - Install I2P and configure to run at startup on Ubuntu/Debian

set -e

echo "Updating package lists..."
sudo apt update -y

echo "Installing Java (required for I2P)..."
sudo apt install default-jre -y

echo "Downloading I2P installer..."
wget https://download.i2p2.de/releases/0.9.52/i2pinstall_0.9.52.jar -O i2pinstall.jar

echo "Running I2P installer in console mode..."
java -jar i2pinstall.jar -console

echo "Setting up I2P to start automatically at boot..."
# This assumes the default I2P installation path
if [ -f /usr/local/i2p/i2prouter ] || [ -f /opt/i2p/i2prouter ]; then
    sudo cp /usr/local/i2p/i2prouter /usr/bin/i2prouter 2>/dev/null || true
    sudo cp /opt/i2p/i2prouter /usr/bin/i2prouter 2>/dev/null || true
fi

echo "Creating systemd service for I2P..."
SERVICE_FILE="/etc/systemd/system/i2p.service"
sudo bash -c "cat > $SERVICE_FILE" <<EOL
[Unit]
Description=I2P Router
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/i2prouter start
ExecStop=/usr/bin/i2prouter stop
User=$USER
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOL

echo "Reloading systemd daemon..."
sudo systemctl daemon-reload
echo "Enabling I2P service..."
sudo systemctl enable i2p.service
echo "Starting I2P service..."
sudo systemctl start i2p.service

echo "I2P installation complete! Check status with: sudo systemctl status i2p.service"