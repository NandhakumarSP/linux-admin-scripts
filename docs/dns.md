# DNS — BIND9 Internal Zone (Ubuntu)

DNS (Domain Name System) translates names like `app.lab.local` into IPs. Running your
own internal DNS gives you human-friendly names and central control: change a service's
IP once in DNS and every client using the name follows.

> All addresses below are documentation/private examples — replace with your own.

## Common record types
- **A**: hostname → IPv4 (`app.lab.local` → `192.168.10.50`)
- **AAAA**: hostname → IPv6
- **CNAME**: alias → canonical name
- **MX**: mail handler for a domain
- **PTR**: reverse lookup (IP → name)

## Install BIND9
```bash
sudo apt update
sudo apt install bind9 dnsutils
sudo systemctl status bind9
```

## Options — `/etc/bind/named.conf.options`
```
options {
    directory "/var/cache/bind";
    listen-on { any; };
    allow-query { any; };
    recursion yes;
    // forwarders { 1.1.1.1; 8.8.8.8; };   // optional upstream resolvers
    dnssec-validation auto;
};
```

## Define a zone — `/etc/bind/named.conf.local`
```
zone "lab.local" {
    type master;
    file "/etc/bind/db.lab.local";
};

zone "10.168.192.in-addr.arpa" {     // reverse zone for 192.168.10.0/24
    type master;
    file "/etc/bind/db.192.168.10";
};
```

## Forward zone — `/etc/bind/db.lab.local`
```
$TTL    604800
@       IN      SOA     ns1.lab.local. admin.lab.local. (
                        1         ; Serial
                        604800    ; Refresh
                        86400     ; Retry
                        2419200   ; Expire
                        604800 )  ; Negative Cache TTL

        IN      NS      ns1.lab.local.

ns1     IN      A       192.168.10.10
server1 IN      A       192.168.10.20
ldap    IN      A       192.168.10.30
```

## Reverse zone — `/etc/bind/db.192.168.10`
```
$TTL    604800
@       IN      SOA     ns1.lab.local. admin.lab.local. ( 1 604800 86400 2419200 604800 )
        IN      NS      ns1.lab.local.
10      IN      PTR     ns1.lab.local.
20      IN      PTR     server1.lab.local.
30      IN      PTR     ldap.lab.local.
```

## Validate and restart
```bash
sudo named-checkconf
sudo named-checkzone lab.local /etc/bind/db.lab.local
sudo named-checkzone 10.168.192.in-addr.arpa /etc/bind/db.192.168.10
sudo systemctl restart bind9
```

## Point a client and test
Set DNS in `/etc/systemd/resolved.conf`:
```
[Resolve]
DNS=192.168.10.10
```
```bash
sudo systemctl restart systemd-resolved
dig server1.lab.local
dig -x 192.168.10.20
```

## Automated setup script
A `setup-bind9.sh` you can adapt — edit the CONFIG block first:
```bash
#!/usr/bin/env bash
set -e
# ====== CONFIG - EDIT ======
DNS_IP="192.168.10.10"            # IP of this DNS server
ZONE_NAME="lab.local"             # internal domain
REVERSE_NET="10.168.192"          # reverse zone prefix for 192.168.10.0/24
ADMIN_EMAIL="admin.lab.local."    # SOA email form
# ===========================

apt update -y
apt install -y bind9 bind9-utils bind9-dnsutils dns-root-data

cat >/etc/bind/named.conf.options <<EOF
options {
    directory "/var/cache/bind";
    listen-on { any; };
    listen-on-v6 { any; };
    allow-query { any; };
    recursion yes;
    forwarders { 1.1.1.1; 8.8.8.8; };
    dnssec-validation auto;
};
EOF

cat >/etc/bind/named.conf.local <<EOF
zone "${ZONE_NAME}" {
    type master;
    file "/etc/bind/db.${ZONE_NAME}";
};
zone "${REVERSE_NET}.in-addr.arpa" {
    type master;
    file "/etc/bind/db.${REVERSE_NET}";
};
EOF

cat >/etc/bind/db.${ZONE_NAME} <<EOF
\$TTL    604800
@       IN      SOA     ns1.${ZONE_NAME}. ${ADMIN_EMAIL} ( 1 604800 86400 2419200 604800 )
        IN      NS      ns1.${ZONE_NAME}.
ns1     IN      A       ${DNS_IP}
server1 IN      A       ${DNS_IP}
EOF

LAST_OCTET=$(echo "${DNS_IP}" | awk -F. '{print $4}')
cat >/etc/bind/db.${REVERSE_NET} <<EOF
\$TTL    604800
@       IN      SOA     ns1.${ZONE_NAME}. ${ADMIN_EMAIL} ( 1 604800 86400 2419200 604800 )
        IN      NS      ns1.${ZONE_NAME}.
${LAST_OCTET}      IN      PTR     ns1.${ZONE_NAME}.
EOF

named-checkconf
named-checkzone "${ZONE_NAME}" /etc/bind/db.${ZONE_NAME}
systemctl restart named
command -v ufw >/dev/null 2>&1 && ufw allow 53
echo "Done. Test: dig ns1.${ZONE_NAME} @${DNS_IP}"
```
