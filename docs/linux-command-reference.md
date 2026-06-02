# Linux Command Reference

A categorized cheat sheet of the tools a Linux sysadmin reaches for day to day.

## Core System Tools
| Command | Purpose |
|---|---|
| `ls`, `cd`, `cp`, `mv`, `rm` | Basic file operations |
| `find`, `locate`, `which`, `whereis` | Searching for files |
| `man`, `info`, `help` | Manuals and documentation |
| `alias`, `history` | Shell shortcuts and command history |

## File and Text Processing
| Command | Purpose |
|---|---|
| `cat`, `less`, `more` | Viewing files |
| `head`, `tail` | Show beginning/end of files |
| `cut`, `awk`, `sed`, `tr` | Parsing and transforming text |
| `grep`, `egrep`, `fgrep` | Searching inside files |
| `sort`, `uniq`, `wc` | Sorting, counting, filtering |

## File System & Storage
| Command | Purpose |
|---|---|
| `mount`, `umount` | Attach/detach file systems |
| `df`, `du` | Disk usage |
| `lsblk`, `blkid`, `parted`, `fdisk` | Partitioning and identification |
| `mkfs`, `tune2fs`, `e2fsck` | File system creation and repair |
| ACL | Advanced file permissions (see `docs/acl.md`) |
| LVM | Dynamic disk management |
| AutoFS | Auto-mounting file systems (see `docs/autofs.md`) |

## User and Permission Management
| Command | Purpose |
|---|---|
| `adduser`, `useradd`, `usermod`, `userdel` | User management |
| `passwd`, `chage` | Passwords and aging |
| `groupadd`, `groupdel`, `gpasswd` | Group management |
| `chmod`, `chown`, `umask` | File permissions |
| `su`, `sudo`, `visudo` | Superuser access |

## Process and System Monitoring
| Command | Purpose |
|---|---|
| `top`, `htop` | Monitor processes |
| `ps`, `kill`, `nice`, `renice` | Process control |
| `uptime`, `vmstat`, `iostat` | System performance |
| `free`, `sar` | Memory and resource usage |
| `journalctl`, `dmesg` | System logs |

## Networking
| Command | Purpose |
|---|---|
| `ip`, `ifconfig` (deprecated) | Network configuration |
| `ping`, `traceroute` | Network testing |
| `netstat`, `ss` | Socket/port status |
| `nmap`, `tcpdump`, `wireshark` | Network diagnostics |
| `scp`, `rsync`, `wget`, `curl` | File transfers and web access |

## Package Management
| Command | Purpose |
|---|---|
| `apt`, `dpkg` | Debian/Ubuntu |
| `yum`, `dnf`, `rpm` | RHEL/CentOS/Fedora |
| `zypper` | openSUSE |
| `snap`, `flatpak` | Universal package managers |

## Shell Scripting & Automation
| Command | Purpose |
|---|---|
| `bash`, `sh`, `zsh` | Shells for scripting |
| `crontab`, `at` | Scheduled jobs |
| `systemd` timers | Modern job scheduling |
| `expect` | Automate interactive prompts |

## Security
| Command | Purpose |
|---|---|
| `ufw`, `firewalld`, `iptables` | Firewall configuration |
| `fail2ban` | Intrusion prevention |
| SELinux, AppArmor | Mandatory access control |
| `auditd` | Security auditing |

## System Administration
| Command | Purpose |
|---|---|
| `systemctl`, `journalctl` | systemd services and logs |
| `hostnamectl`, `timedatectl`, `localectl` | System settings |
| `logrotate` | Log management |
| `lsmod`, `modprobe` | Kernel module management |
| `strace`, `lsof` | Debugging and open files |
| `chroot`, `docker`, `podman` | Containers and isolation |

## Learning Tips
- Practice in a VM or cloud VPS (Ubuntu Server on VirtualBox/AWS).
- Use `man <command>` often.
- Read logs and solve real errors — it's the best teacher.
- Practice on OverTheWire, TryHackMe, or the Linux Upskill Challenge.
