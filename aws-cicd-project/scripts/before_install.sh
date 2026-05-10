#!/bin/bash
# before_install.sh
# Runs BEFORE the new app files are copied to EC2
# Installs Node.js if not already installed

set -e  # Exit on any error

echo "======================================="
echo "  [BeforeInstall] Starting setup..."
echo "======================================="

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
  echo "Node.js not found. Installing..."
  curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
  yum install -y nodejs
  echo "Node.js installed: $(node --version)"
else
  echo "Node.js already installed: $(node --version)"
fi

# Ensure npm is available
echo "npm version: $(npm --version)"

# Create app directory if it doesn't exist
mkdir -p /home/ec2-user/app

# Set correct ownership
chown -R ec2-user:ec2-user /home/ec2-user/app

echo "======================================="
echo "  [BeforeInstall] Setup complete!"
echo "======================================="
