#!/bin/bash
#
# Nagios Core (latest release) install on Ubuntu, including Nagios Plugins.
# Builds from source via the GitHub release tarballs.
#
# Usage: sudo ./nagios_core_install.sh
#
# NOTE: Edit the admin credentials below before running.

set -e

# ====== CONFIG - EDIT BEFORE RUNNING ======
NAGIOS_ADMIN_USER="nagiosadmin"
NAGIOS_ADMIN_PASS="ChangeMe_StrongPassword"   # <-- CHANGE THIS before exposing the web UI.
# ==========================================

# Require root
if [ "$(id -u)" -ne "0" ]; then
  echo "This script must be run as root or with sudo"
  exit 1
fi

echo "==> Installing build dependencies..."
apt-get update
apt-get install -y autoconf gcc libc6 make wget unzip apache2 php libapache2-mod-php libgd-dev ufw
apt-get install -y openssl libssl-dev

echo "==> Downloading and extracting latest Nagios Core..."
cd /tmp
wget -O nagioscore.tar.gz "$(wget -q -O - https://api.github.com/repos/NagiosEnterprises/nagioscore/releases/latest | grep '"browser_download_url":' | grep -o 'https://[^"]*')"
tar xzf nagioscore.tar.gz

echo "==> Building Nagios Core..."
cd /tmp/nagios-*
./configure --with-httpd-conf=/etc/apache2/sites-enabled
make all
make install-groups-users
usermod -a -G nagios www-data
make install
make install-daemoninit
make install-commandmode
make install-config
make install-webconf

echo "==> Enabling Apache modules and firewall rule..."
a2enmod rewrite
a2enmod cgi
ufw allow Apache

echo "==> Creating Nagios web admin user '${NAGIOS_ADMIN_USER}'..."
htpasswd -b -c /usr/local/nagios/etc/htpasswd.users "${NAGIOS_ADMIN_USER}" "${NAGIOS_ADMIN_PASS}"

echo "==> Restarting Apache and starting Nagios..."
systemctl restart apache2.service
systemctl start nagios.service

echo "==> Installing Nagios Plugins..."
apt-get install -y autoconf gcc libc6 libmcrypt-dev make libssl-dev wget bc gawk dc build-essential snmp libnet-snmp-perl gettext
cd /tmp
wget -O nagios-plugins.tar.gz "$(wget -q -O - https://api.github.com/repos/nagios-plugins/nagios-plugins/releases/latest | grep '"browser_download_url":' | grep -o 'https://[^"]*')"
tar zxf nagios-plugins.tar.gz
cd /tmp/nagios-plugins-*
./configure
make
make install

echo "==> Restarting Nagios..."
systemctl restart nagios.service
systemctl status nagios.service --no-pager || true

echo "==> Done. Web UI: http://<server-ip>/nagios  (login: ${NAGIOS_ADMIN_USER})"
