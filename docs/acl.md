# ACL — Access Control Lists in Linux

ACL (Access Control List) provides a finer-grained permission system than the
traditional Linux `rwx` for user/group/others. It lets you grant or deny
permissions to *specific* additional users or groups without changing ownership.

## Why use ACL?
Standard permissions only allow one owner, one group, and "others". ACL lets you,
for example, give one extra user read access, or deny write to one user in a group.
It doesn't replace traditional permissions — it adds flexibility, which is useful in
multi-user environments.

## Enable ACL on a filesystem (usually already on for ext4/xfs)
Temporary remount:
```bash
sudo mount -o remount,acl /mountpoint
```
Permanent (in `/etc/fstab`):
```
UUID=xxxx  /home  ext4  defaults,acl  0  2
```

## Set ACL
```bash
setfacl -m u:bob:r  project.txt   # give user 'bob' read
setfacl -m u:bob:rw project.txt   # give user 'bob' read + write
```

## View ACL
```bash
getfacl project.txt
```
Example output:
```
# file: project.txt
# owner: alice
# group: devs
user::rw-
user:bob:r--
group::r--
mask::r--
other::---
```

## Remove an ACL entry
```bash
setfacl -x u:bob project.txt
```

## Install ACL tools
```bash
sudo apt install acl        # Debian/Ubuntu
sudo yum install acl        # RHEL/CentOS/Fedora
```

## Summary
| Command | Description |
|---|---|
| `setfacl -m` | Add or modify an ACL |
| `getfacl` | View ACLs |
| `setfacl -x` | Remove an ACL entry |
