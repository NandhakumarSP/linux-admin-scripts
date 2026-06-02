#!/bin/bash
#
# Set up a simple Samba file share on Ubuntu.
# Creates a shared directory, appends a share definition to smb.conf,
# and adds a Samba user.
#
# Usage: sudo ./samba_setup.sh
#
# NOTE: edit the variables below to suit your environment.

set -e

# ====== CONFIG - EDIT BEFORE RUNNING ======
SHARE_DIR="/media/samba/shared"
SAMBA_USER="smbuser"   # <-- change to the username you want for Samba access
# ==========================================

echo "==> Updating system and installing Samba..."
apt update && apt install -y samba

echo "==> Creating shared directory at $SHARE_DIR..."
mkdir -p "$SHARE_DIR"
chmod -R 0775 "$SHARE_DIR"
chown -R nobody:nogroup "$SHARE_DIR"

echo "==> Backing up existing smb.conf..."
cp /etc/samba/smb.conf /etc/samba/smb.conf.bak

echo "==> Appending share configuration..."
bash -c "cat >> /etc/samba/smb.conf" <<EOL

[Shared]
   path = $SHARE_DIR
   browseable = yes
   read only = no
   guest ok = yes
   force user = nobody
EOL

echo "==> Adding Samba user: $SAMBA_USER"
adduser --no-create-home --disabled-password --gecos "" "$SAMBA_USER" || true
smbpasswd -a "$SAMBA_USER"
smbpasswd -e "$SAMBA_USER"

echo "==> Restarting Samba..."
systemctl restart smbd

echo "==> Allowing Samba through UFW..."
ufw allow samba
ufw status verbose

echo "==> Validating configuration..."
testparm

echo "[+] Samba setup complete. Access the share from another machine with:"
echo "    \\\\<your-server-ip>\\Shared"
