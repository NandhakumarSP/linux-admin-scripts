# AutoFS — On-Demand Filesystem Mounting

AutoFS automatically mounts filesystems (network shares, USB drives) when they're
accessed and unmounts them when idle. This saves resources and avoids boot issues
from unavailable drives.

## How it works
1. AutoFS watches specific directories.
2. When you access a subdirectory, it mounts the corresponding filesystem.
3. After a period of inactivity, it automatically unmounts.

## Important files
| File | Purpose |
|---|---|
| `/etc/auto.master` | Main config — lists directories to watch |
| `/etc/auto.nfs` (example map) | Defines what to mount and where |

## Example configuration

`/etc/auto.master`:
```
/mnt/nfs  /etc/auto.nfs  --timeout=60
```
- Watch `/mnt/nfs`, use the rules in `/etc/auto.nfs`, auto-unmount after 60s idle.

`/etc/auto.nfs`:
```
share1  -rw,soft,intr  nfs-server:/export/share1
share2  -rw,soft,intr  nfs-server:/export/share2
```
Accessing `/mnt/nfs/share1` mounts `nfs-server:/export/share1`.

## Managing the service
```bash
sudo systemctl enable --now autofs   # start + enable on boot
sudo systemctl restart autofs        # restart after config changes
mount | grep autofs                  # check active AutoFS mounts
```

## Good for
NFS, SMB/CIFS, USB, or CD-ROM mounts where you want them mounted only when needed.
