# Linux Admin Scripts

A collection of bash automation scripts and reference notes from hands-on Linux
system administration — monitoring stacks, virtualization, file sharing, and mail
relay setup on Ubuntu/Debian (and a few RHEL notes). Built and used while running
multi-distro server fleets; cleaned up here for reuse.

Every script is idempotent-friendly where practical, requires root, and keeps its
editable settings in a clearly marked `CONFIG` block at the top. **No real
credentials, hostnames, or IPs are committed** — placeholders only.

## Contents

### `monitoring/`
| Script | What it does |
|---|---|
| `zabbix_install.sh` | Installs Zabbix 7.2 server + frontend + agent on Ubuntu 22.04 (MySQL backend), and optionally the web service + headless Chrome for scheduled PDF reports. |
| `nagios_core_install.sh` | Builds and installs the latest Nagios Core + Nagios Plugins from source, sets up the Apache web UI and admin user. |

### `virtualization/`
| Script | What it does |
|---|---|
| `kvm_setup.sh` | Headless KVM/QEMU + libvirt install for Ubuntu 20.04/22.04, verifies CPU virtualization, adds regular users to the `libvirt` group. |
| `cockpit_install.sh` | Installs the Cockpit web console + Machines module for browser-based VM management at `https://<host>:9090`. |

### `file-sharing/`
| Script | What it does |
|---|---|
| `samba_setup.sh` | Sets up a Samba share on Ubuntu — shared directory, `smb.conf` entry, Samba user, firewall rule. |

### `mail/`
| Script | What it does |
|---|---|
| `postfix_relay_setup.sh` | Configures Postfix as a send-only relay via an upstream SMTP smarthost with SASL auth and sender rewriting. |

### `docs/`
Reference notes built up while learning/operating these systems:
- `linux-command-reference.md` — categorized sysadmin command cheat sheet
- `acl.md` — fine-grained file permissions with ACL
- `autofs.md` — on-demand filesystem mounting
- `ldap.md` — OpenLDAP server + SSSD client authentication
- `dns.md` — BIND9 internal DNS zones (+ a setup script)
- `syncthing.md` — two-way folder sync between hosts
- `reset-root-password.md` — root password recovery (RHEL)

## Usage

> ⚠️ **Read each script and edit its `CONFIG` block before running.** Several scripts
> install system packages, modify service configs, and open firewall ports.

```bash
git clone https://github.com/NandhakumarSP/linux-admin-scripts.git
cd linux-admin-scripts
chmod +x monitoring/zabbix_install.sh
sudo ./monitoring/zabbix_install.sh
```

Most scripts target **Ubuntu 20.04/22.04**. The Nagios and Zabbix scripts assume a
fresh server. Test in a VM before running on anything you care about.

## License

MIT — see [LICENSE](LICENSE).
