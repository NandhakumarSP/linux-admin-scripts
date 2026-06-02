# Syncthing — Two-Way Folder Sync (RHEL ↔ Ubuntu)

Syncthing keeps folders synchronized across machines over the LAN, peer-to-peer, with
no central server. This note sets up two-way replication between a RHEL host and an
Ubuntu host.

> IP addresses below are examples — replace with your own.

## Ubuntu side

Install:
```bash
sudo apt update
sudo apt install syncthing -y
```
Run it (foreground):
```bash
syncthing
```
Or as a user service (desktop session, not root):
```bash
systemctl --user enable syncthing
systemctl --user start syncthing
```
Web GUI: `http://127.0.0.1:8384`.

To reach the GUI from another machine, edit `~/.config/syncthing/config.xml` and
change the GUI address from `127.0.0.1:8384` to `0.0.0.0:8384`, then restart.

## RHEL side (manual binary, no subscription needed)
```bash
wget https://github.com/syncthing/syncthing/releases/download/v1.29.7/syncthing-linux-amd64-v1.29.7.tar.gz
tar -xvzf syncthing-linux-amd64-v1.29.7.tar.gz
cd syncthing-linux-amd64-v1.29.7
./syncthing -no-browser -gui-address="http://0.0.0.0:8384"
```
GUI then at `http://192.168.1.50:8384` (this host's IP).

Open the firewall ports:
```bash
firewall-cmd --add-port=8384/tcp --permanent    # web GUI
firewall-cmd --add-port=22000/tcp --permanent   # sync protocol
firewall-cmd --add-port=21027/udp --permanent   # discovery
firewall-cmd --reload
```

## Pair the devices
1. Each instance shows a **Device ID** in its web UI.
2. On each side: **Add Remote Device** → paste the other machine's Device ID → Save.
3. Accept the incoming device prompt on the other side.

## Share folders
- On RHEL: share `/media/replicaA` with the Ubuntu device.
- On Ubuntu: accept the share and point it at e.g. `~/replicaB`.

Files now sync both ways: a change in either folder propagates to the other.

## Notes
- Don't run Syncthing as root — run it as a regular user.
- TLS warnings can appear due to missing root CA trust, but LAN sync works without
  relying on relays.
