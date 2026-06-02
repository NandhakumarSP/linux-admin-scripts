# Resetting the Root Password (RHEL / CentOS)

Two approaches depending on whether Secure Boot can be disabled.

## Option 1: Temporarily disable Secure Boot, then edit GRUB
1. Reboot and enter BIOS/UEFI (`F2`, `F10`, `DEL`, or `ESC` during boot).
2. Disable **Secure Boot**, save, reboot.
3. At the GRUB menu, press `e` to edit.
4. On the `linux` line, replace `ro` with `rw init=/bin/bash`.
5. Press `Ctrl + X` to boot into a root shell.
6. Reset the password, then relabel SELinux and hand off to init:
   ```bash
   passwd
   touch /.autorelabel
   exec /sbin/init
   ```
7. Re-enable Secure Boot afterwards if needed.

## Option 2: Boot from a Live/Rescue ISO (when Secure Boot can't be disabled)
Useful on managed servers or cloud VMs.
1. Boot from a RHEL/CentOS Live DVD/ISO.
2. Choose **Troubleshooting → Rescue a Red Hat Enterprise Linux system**.
3. Mount the system under `/mnt/sysimage` when prompted.
4. `chroot` into it and reset:
   ```bash
   chroot /mnt/sysimage
   passwd
   touch /.autorelabel
   exit
   reboot
   ```

## Summary
| Situation | Fix |
|---|---|
| Secure Boot enabled (GRUB edit fails) | Disable Secure Boot, then edit GRUB |
| Secure Boot can't be disabled | Boot a Live/Rescue ISO and `chroot` to reset |
