#!/bin/bash
#
# Zabbix 7.2 server install + setup on Ubuntu 22.04 (MySQL backend)
# Optionally sets up the Zabbix web service + headless Chrome for scheduled reports.
#
# Usage: sudo ./zabbix_install.sh
#
# NOTE: Edit the variables below before running. Never ship real passwords.

set -e

# ====== CONFIG - EDIT BEFORE RUNNING ======
ZABBIX_URL="https://repo.zabbix.com/zabbix/7.2/release/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_7.2+ubuntu22.04_all.deb"
DB_PASSWORD="ChangeMe_StrongPassword"   # <-- CHANGE THIS. Used for the 'zabbix' MySQL user.
ZABBIX_SERVER_IP="192.168.1.10"         # <-- IP/host of this Zabbix server (used by the web service URL)
# ==========================================

# Require root
if [ "$(id -u)" -ne "0" ]; then
  echo "This script must be run as root or with sudo"
  exit 1
fi

echo "==> Downloading Zabbix repository package..."
wget -O zabbix-release.deb "$ZABBIX_URL" || { echo "Failed to download Zabbix package."; exit 1; }

echo "==> Installing Zabbix repository..."
dpkg -i zabbix-release.deb || { echo "Failed to install Zabbix package."; exit 1; }
apt update

echo "==> Installing Zabbix server, frontend, agent and MySQL..."
apt install -y zabbix-server-mysql zabbix-agent zabbix-apache-conf zabbix-sql-scripts zabbix-frontend-php
apt install -y mysql-server

echo "==> Starting and enabling MySQL..."
systemctl start mysql
systemctl enable mysql

echo "==> Creating Zabbix database and user..."
mysql -uroot -e "CREATE DATABASE zabbix CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;"
mysql -uroot -e "CREATE USER 'zabbix'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';"
mysql -uroot -e "GRANT ALL PRIVILEGES ON zabbix.* TO 'zabbix'@'localhost';"
mysql -uroot -e "SET GLOBAL log_bin_trust_function_creators = 1;"

echo "==> Importing initial schema (this can take a minute)..."
zcat /usr/share/zabbix/sql-scripts/mysql/server.sql.gz | mysql --default-character-set=utf8mb4 -uzabbix -p"${DB_PASSWORD}" zabbix

echo "==> Re-disabling log_bin_trust_function_creators..."
mysql -uroot -e "SET GLOBAL log_bin_trust_function_creators = 0;"

echo "==> Pointing Zabbix server at the database..."
sed -i "s/^# DBPassword=.*/DBPassword=${DB_PASSWORD}/" /etc/zabbix/zabbix_server.conf
sed -i 's/^EnableGlobalScript=0.*/EnableGlobalScript=1/' /etc/zabbix/zabbix_server.conf

echo "==> Restarting and enabling services..."
systemctl restart zabbix-server zabbix-agent apache2
systemctl enable zabbix-server zabbix-agent apache2

echo "==> Zabbix server install complete on Ubuntu 22.04."
echo "    Finish setup in the web UI at http://${ZABBIX_SERVER_IP}/zabbix"

# ---------------------------------------------------------------------------
# OPTIONAL: Web service + headless Chrome for scheduled PDF reports
# ---------------------------------------------------------------------------
echo "==> (Optional) Installing Zabbix web service for scheduled reports..."
apt install -y zabbix-web-service

# Install Google Chrome (required by the web service for rendering reports)
echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list
wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /usr/share/keyrings/google-chrome.gpg
apt update
apt install -y google-chrome-stable
google-chrome-stable --version

# Set the report writer URL. Edit StartReportWriters / WebServiceURL in zabbix_server.conf:
#   StartReportWriters=3
#   WebServiceURL=http://${ZABBIX_SERVER_IP}:10053/report

mkdir -p /var/lib/zabbix/.config/google-chrome
chown -R zabbix:zabbix /var/lib/zabbix
chmod -R 755 /var/lib/zabbix

systemctl enable zabbix-web-service.service --now
systemctl restart zabbix-server.service
systemctl restart zabbix-web-service

echo "==> Done. Configure StartReportWriters + WebServiceURL in /etc/zabbix/zabbix_server.conf as noted above."
