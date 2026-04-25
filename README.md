# Rocky Linux 9.7 — Enterprise Linux Administration Lab

A comprehensive, hands-on Linux administration lab built on **Rocky Linux 9.7** in VMware Workstation, simulating a real enterprise server environment. This project covers everything a professional Linux Administrator handles daily — from user management and storage to monitoring, security hardening, and automation.

---

## Project Overview

| Item | Detail |
|------|--------|
| **OS** | Rocky Linux 9.7 (RHEL-compatible) |
| **Platform** | VMware Workstation |
| **Duration** | 7 Phases |
| **Focus** | Enterprise Linux Administration |
| **Relevance** | RHCSA exam objectives |

---

## Lab Structure

```
rocky-linux-admin-lab/
├── phase-1-foundations/
│   └── README.md
├── phase-2-users-permissions/
│   └── README.md
├── phase-3-storage/
│   └── README.md
├── phase-4-networking/
│   └── README.md
├── phase-5-monitoring/
│   └── README.md
├── phase-6-security/
│   └── README.md
├── phase-7-automation/
│   └── README.md
└── README.md
```

---

## Phase 1 — System Foundations

**Objective:** Establish a production-ready server baseline on a fresh Rocky Linux 9.7 installation.

**Skills practised:**
- Filesystem Hierarchy Standard (FHS) — explored `/etc`, `/var`, `/proc`, `/sys`, `/home`
- System information gathering — `hostnamectl`, `uname`, `lscpu`, `free`, `df`
- Hostname configuration for a server environment (`rocky-admin-lab`)
- SSH service management — verifying, enabling, and hardening `sshd`
- Initial user creation with `useradd`, `passwd`

**Key commands:**
```bash
hostnamectl set-hostname rocky-admin-lab
systemctl enable --now sshd
uname -a && lscpu && free -h && df -h
```

---

## Phase 2 — User & Permission Management

**Objective:** Simulate a real company environment with departments, users, groups, and granular access control.

**Skills practised:**
- Created 5 department users across 3 groups: `developers`, `operations`, `hr`
- Configured directory permissions with `chmod`, `chown`, and group ownership
- Implemented **ACLs** (`setfacl`/`getfacl`) for fine-grained cross-department access
- Configured `sudo` access with restricted command policies via `visudo`
- Enforced password aging policies with `chage` (90-day expiry, 14-day warnings)
- Applied **SGID** bit on department directories for automatic group inheritance

**Key commands:**
```bash
useradd -m -s /bin/bash -G developers ahmed.dev
setfacl -m u:omar.ops:r-x /company/developers
getfacl /company/developers
chage -M 90 -m 7 -W 14 ahmed.dev
chmod g+s /company/developers
```

**Company directory structure created:**
```
/company/
├── developers/   (770, SGID, ACL: omar.ops r-x)
├── operations/   (770)
├── hr/           (770)
└── shared/       (775, ACL: khaled.hr r-x)
```

---

## Phase 3 — Storage & Filesystem Management

**Objective:** Manage disks, partitions, and logical volumes the way companies do in production.

**Skills practised:**
- Disk inspection with `lsblk`, `fdisk -l`, `blkid`
- Partition creation with `fdisk` — primary partitions on a new virtual disk
- Filesystem creation — `ext4` and `xfs` (the default RHEL filesystem)
- Persistent mounts via `/etc/fstab` using UUIDs
- Full **LVM** workflow: `pvcreate` → `vgcreate` → `lvcreate`
- **Live volume extension** with `lvextend` + `resize2fs` — no downtime
- Disk usage monitoring with `du`, `df`, and `find`

**Key commands:**
```bash
fdisk /dev/sdb
mkfs.xfs /dev/sdb2
pvcreate /dev/sdb2
vgcreate company_vg /dev/sdb2
lvcreate -L 200M -n lv_data company_vg
lvextend -L +50M /dev/company_vg/lv_data
resize2fs /dev/company_vg/lv_data
```

---

## Phase 4 — Networking & Services

**Objective:** Configure server networking, manage system services, and harden SSH like a production environment.

**Skills practised:**
- Static IP configuration with `nmcli`
- Service lifecycle management with `systemd` — start, stop, enable, reload
- Apache (`httpd`) installation and configuration
- **firewalld** — zones, services, port rules, rich rules, and rate limiting
- **SSH hardening** — changed port, disabled root login, restricted users, key-based auth
- SSH key pair generation and `authorized_keys` deployment
- Network monitoring with `ss`, `ip`, `iftop`
- Created a **custom systemd service** (`lab-monitor`) from scratch

**Key commands:**
```bash
nmcli connection modify ens33 ipv4.method manual ipv4.addresses 192.168.1.100/24
firewall-cmd --permanent --add-rich-rule='rule service name="ssh" limit value="3/m" accept'
ssh-keygen -t rsa -b 4096
systemctl enable --now lab-monitor
```

---

## Phase 5 — System Monitoring & Logging

**Objective:** Master every monitoring tool used in enterprise Linux environments — from CLI tools to a full Prometheus/Grafana observability stack.

### CLI Monitoring Tools

| Tool | Purpose |
|------|---------|
| `top` / `htop` | Real-time CPU, memory, process monitoring |
| `vmstat` | Memory, swap, and CPU statistics |
| `iostat` | Disk I/O performance |
| `sar` | Historical system activity reports |
| `free` | Memory usage overview |
| `ps` / `pgrep` | Process inspection and management |
| `watch` | Continuous command output monitoring |
| `ss` | Socket and network connection monitoring |

### Log Management

- **journalctl** — filtering by service, time, priority, and user
- **/var/log/secure** — SSH login monitoring and failed attempt analysis
- **/var/log/messages** — general system event monitoring

### Prometheus + Node Exporter + Grafana Stack

- Deployed **Prometheus** as a metrics collection server
- Deployed **Node Exporter** to expose system metrics (CPU, RAM, disk, network)
- Connected **Grafana** to Prometheus as a data source
- Imported the **Node Exporter Full dashboard** (ID: 1860) for full server visibility

**Key commands:**
```bash
sar -u -s 10:00:00 -e 12:00:00
journalctl -u sshd --since "1 hour ago" -p err
grep "Failed password" /var/log/secure | awk '{print $11}' | sort | uniq -c | sort -rn
systemctl status prometheus node_exporter grafana-server
```

---

## Phase 6 — Security & Hardening

**Objective:** Harden the server following enterprise security standards and CIS Benchmark guidelines.

**Skills practised:**
- **SELinux** — enforcing mode, contexts, booleans, policy troubleshooting with `audit2why` and `audit2allow`
- **auditd** — custom audit rules for `/etc/passwd`, `/etc/sudoers`, `/company/`, SSH config
- **firewalld** advanced — custom zones, rich rules, IP blocking, SSH rate limiting
- **fail2ban** — brute force protection on SSH with custom ban time and retry limits
- **System hardening** — disabled unused filesystems, set strict file permissions, configured `pwquality`, applied kernel security parameters via `sysctl`
- **Lynis** security audit — reviewed hardening index score and addressed warnings
- **rkhunter** rootkit scanning

**Key commands:**
```bash
sestatus && getenforce
ausearch -m avc -ts recent | audit2why
auditctl -w /etc/passwd -p wa -k passwd_changes
fail2ban-client status sshd
sysctl -p /etc/sysctl.d/hardening.conf
lynis audit system
```

**Kernel parameters hardened:**
```bash
net.ipv4.tcp_syncookies = 1       # SYN flood protection
net.ipv4.ip_forward = 0           # Disable IP forwarding
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.all.log_martians = 1
```

---

## Phase 7 — Automation & Scripting

**Objective:** Automate repetitive admin tasks using Bash scripts, cron jobs, systemd timers, and Ansible.

### Bash Scripts Written

| Script | Description |
|--------|-------------|
| `system-health.sh` | Checks CPU, RAM, disk, and service status with color-coded output |
| `user-manager.sh` | Interactive menu-driven user management tool |
| `backup.sh` | Automated backup with retention policy and logging |

### Scheduling

- **Cron jobs** — health check daily at 08:00, backup daily at 02:00, weekly full backup
- **systemd timers** — `health-check.timer` running hourly with persistent tracking

### Ansible Playbooks

| Playbook | Description |
|----------|-------------|
| `system-setup.yml` | Installs essential tools, ensures services running, creates directory structure |
| `user-management.yml` | Creates department groups and users with password policies |

### Log Rotation

- Configured `logrotate` for all custom script logs — daily rotation, 7-day retention, compressed

**Key commands:**
```bash
chmod +x ~/scripts/system-health.sh
sudo ~/scripts/system-health.sh
ansible-playbook -i inventory/hosts playbooks/system-setup.yml
systemctl list-timers
```

---

## Skills Summary

| Category | Technologies |
|----------|-------------|
| **Operating System** | Rocky Linux 9.7 / RHEL-compatible |
| **User Management** | useradd, groupadd, ACLs, sudo, chage, PAM |
| **Storage** | LVM, fdisk, mkfs, fstab, ext4, xfs |
| **Networking** | nmcli, firewalld, SSH, systemd services |
| **Monitoring** | top, htop, vmstat, iostat, sar, journalctl, Prometheus, Grafana |
| **Security** | SELinux, auditd, fail2ban, Lynis, rkhunter, sysctl hardening |
| **Automation** | Bash scripting, cron, systemd timers, Ansible |

---

## Author

**Ahmed Mohsen**
- GitHub: [AAhmedMohsen](https://github.com/AAhmedMohsen)
- LinkedIn: [ahmedmohsenabdelmanam](https://linkedin.com/in/ahmedmohsenabdelmanam)
