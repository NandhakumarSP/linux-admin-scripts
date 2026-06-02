#!/bin/bash
#
# Install the Cockpit web console + Machines module (web UI for managing KVM VMs).
# Pairs well with kvm_setup.sh — gives you a browser UI at https://<host>:9090.
#
# Usage: sudo ./cockpit_install.sh

set -e

echo "==> Updating package lists..."
apt update

echo "==> Installing Cockpit and the Machines (VM) module..."
apt install -y cockpit cockpit-machines

echo "==> Starting and enabling Cockpit..."
systemctl start cockpit
systemctl enable cockpit
systemctl status cockpit --no-pager

echo "==> Checking that Cockpit is listening on port 9090..."
ss -pnltu | grep 9090 || echo "Port 9090 not in use yet — Cockpit may still be starting."

echo "==> Allowing port 9090 through UFW..."
ufw allow 9090/tcp
ufw reload

IP_ADDRESS=$(hostname -I | awk '{print $1}')
echo ""
echo "[+] Cockpit setup complete."
echo "    Access the web console at: https://${IP_ADDRESS}:9090"
echo "    (You'll see a self-signed-certificate warning — that's expected.)"
