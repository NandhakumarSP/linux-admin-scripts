# LDAP — OpenLDAP Server + Client Auth (Ubuntu)

LDAP (Lightweight Directory Access Protocol) is a standard way for apps to talk to
a directory service over TCP/IP. A directory is a read-optimized, tree-shaped
database of people, groups, and devices. Common use: central login — all servers
and apps authenticate users against one directory instead of each keeping its own.

> All values below use the placeholder domain `example.local`. Replace with your own.

## 1. Install the OpenLDAP server
```bash
sudo apt update
sudo apt install slapd ldap-utils
sudo dpkg-reconfigure slapd   # if it didn't prompt during install
```
During the wizard:
- DNS domain name: `example.local`
- Organization name: `Example`
- Admin password: choose and remember
- Allow LDAPv2: No

This creates base DN `dc=example,dc=local` and admin `cn=admin,dc=example,dc=local`.

## 2. Verify it's listening
```bash
sudo systemctl status slapd
sudo ss -tulpn | grep 389        # 389 = standard LDAP port
```

## 3. Test query (anonymous)
```bash
sudo ldapsearch -x -LLL -H ldap://127.0.0.1 -b dc=example,dc=local
```

## 4. Add your first user
`ou_people.ldif`:
```
dn: ou=People,dc=example,dc=local
objectClass: organizationalUnit
ou: People
```
`user.ldif`:
```
dn: uid=testuser,ou=People,dc=example,dc=local
objectClass: inetOrgPerson
objectClass: posixAccount
objectClass: top
cn: Test User
sn: User
uid: testuser
uidNumber: 10000
gidNumber: 10000
homeDirectory: /home/testuser
loginShell: /bin/bash
userPassword: changeme
```
Apply, then verify:
```bash
ldapadd -x -D "cn=admin,dc=example,dc=local" -W -f ou_people.ldif
ldapadd -x -D "cn=admin,dc=example,dc=local" -W -f user.ldif
ldapsearch -x -LLL -H ldap://127.0.0.1 -b "dc=example,dc=local" "uid=testuser"
```

## Structure concepts
- **DN** (Distinguished Name): full path, e.g. `uid=testuser,ou=People,dc=example,dc=local`
- **RDN**: the leftmost part, e.g. `uid=testuser`
- **Entry**: like a row, made of attributes (`cn`, `sn`, `uid`, ...)
- **objectClass**: defines which attributes an entry may/must have (its schema)

## Web UI — phpLDAPadmin (optional)
```bash
sudo apt install -y phpldapadmin      # pulls Apache + PHP
sudo systemctl enable --now apache2
```
Edit `/etc/phpldapadmin/config.php` and set:
```php
$servers->setValue('server','base',array('dc=example,dc=local'));
$servers->setValue('login','bind_id','cn=admin,dc=example,dc=local');
```
Restart Apache, then browse to `http://<ldap-server-ip>/phpldapadmin`.
(LDAP Account Manager / `ldap-account-manager` is a more modern alternative.)

## Client login via SSSD
On the client machine:
```bash
sudo apt install -y sssd-ldap ldap-utils libnss-sss libpam-sss
```
Create `/etc/sssd/sssd.conf`:
```ini
[sssd]
services = nss, pam
domains = LDAP

[domain/LDAP]
id_provider = ldap
auth_provider = ldap
ldap_uri = ldap://<ldap-server-ip>
ldap_search_base = dc=example,dc=local
ldap_user_search_base = ou=People,dc=example,dc=local
ldap_user_object_class = posixAccount
ldap_group_object_class = posixGroup
cache_credentials = True
enumerate = False
```
Then:
```bash
sudo chmod 600 /etc/sssd/sssd.conf
sudo systemctl enable --now sssd
```
Add `sss` to `passwd`, `group`, `shadow` lines in `/etc/nsswitch.conf`, enable PAM with
`sudo pam-auth-update` (tick SSSD), and add to `/etc/pam.d/common-session`:
```
session required pam_mkhomedir.so skel=/etc/skel umask=0022
```
Test: `getent passwd testuser`, then log in as the LDAP user.
