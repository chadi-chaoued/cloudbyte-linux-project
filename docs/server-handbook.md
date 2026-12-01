# CloudByte Server Handbook

Author: Chadi

Last updated: 2026-12-01

## Server overview

CloudByte Solutions is a fictional 12-person startup running a Linux server based on Amazon Linux 2023. The server provides shared storage and controlled file access for the Engineering, Marketing, and Operations teams. It also provides administrative document storage, a shared dropbox, automated backups, and backup retention management.

The project was first built and tested in a local Lima virtual machine and was later deployed to an AWS EC2 t3.micro instance. Both environments use the same project scripts, but their repository paths and cron configurations differ.

The server evolved from basic user and group management into a complete setup with team permissions, onboarding automation, scheduled backups, cleanup, and EC2 deployment.

This handbook records the server layout, user access, scripts, scheduled jobs, routine operations, and verification commands so that another administrator can understand and maintain the system.

## Users and groups

CloudByte runs with twelve staff across three teams: Engineering, Marketing, and Operations. Each team has its own group, and two Operations staff also sit in the `admins` group for sysadmin work. Every user has a standard home directory and a shell login.

| Username | Full name | Group(s) | Department |
|---|---|---|---|
| alice | Alice Tan | engineering | Engineering |
| bob | Bob Patel | engineering | Engineering |
| carol | Carol O'Sullivan | engineering | Engineering |
| dave | Dave Yamamoto | engineering | Engineering |
| emma | Emma Kowalski | marketing | Marketing |
| frank | Frank Nguyen | marketing | Marketing |
| grace | Grace Okafor | marketing | Marketing |
| henry | Henry Mendez | operations | Operations |
| iris | Iris Brennan | operations | Operations |
| jack | Jack Hossain | operations | Operations |
| kate | Kate Reilly | operations, admins | Operations |
| leo | Leo Costa | operations, admins | Operations |

| Group | Members | Access |
|---|---|---|
| engineering | alice, bob, carol, dave | Read/write to `/shared/engineering` |
| marketing | emma, frank, grace | Read/write to `/shared/marketing` |
| operations | henry, iris, jack, kate, leo | Read/write to `/shared/operations` |
| admins | kate, leo | Write to `/shared/company-docs` and `/logs/reports`; read dropbox submissions |

Admins post to the company notice board and reports directories and triage the dropbox; team members write only to their own folder. Least-privilege as usual.

## Server layout

The shared storage structure separates team data, administrative documents, dropbox submissions, and backups.

| Path | Owner:Group | Mode | Purpose |
|---|---|---|---|
| `/shared` | root:root | 755 | Parent directory for shared resources |
| `/shared/engineering` | root:engineering | 2770 | Engineering team files |
| `/shared/marketing` | root:marketing | 2770 | Marketing team files |
| `/shared/operations` | root:operations | 2770 | Operations team files |
| `/shared/company-docs` | root:admins | 775 | Administrative documents |
| `/shared/dropbox` | root:admins | 1773 | Shared dropbox for submissions |
| `/shared/backups` | root:admins | 2770 | Backup archives |
| `/logs/reports` | root:admins | 775 | Administrative reports |

The team directories use the setgid bit (`2`) so that new files inherit the directory's group ownership.

The dropbox uses the sticky bit (`1`). Users can submit files, but cannot freely remove or rename files belonging to other users.

The backups directory is restricted to root and the admins group.

## Scripts inventory

The project contains three executable shell scripts in the `scripts/` directory.

| Script | Purpose | Trigger |
|---|---|---|
| `scripts/onboard-user.sh` | Creates user accounts interactively or from a CSV file. Supports `--dry-run` and `--help`. | Manually by an administrator |
| `scripts/backup-shared.sh` | Creates a date-stamped archive of `/shared` in `/shared/backups`. Excludes the backup directory itself. | Daily root cron job |
| `scripts/cleanup-backups.sh` | Removes backup archives older than seven days. Supports `--preview`. | Weekly root cron job |

The scripts must be run with the appropriate administrative privileges. The backup and cleanup scripts are executed by root through cron.

## Scheduled jobs

Two root cron jobs automate backup creation and retention cleanup.

| Job | Schedule | Command | Log file |
|---|---|---|---|
| Shared backup | Every day at 02:00 | `backup-shared.sh` | `/var/log/cloudbyte-backup.log` |
| Backup cleanup | Every Sunday at 03:00 | `cleanup-backups.sh` | `/var/log/cloudbyte-cleanup.log` |

The repository paths differ between environments:

**Local Lima VM:**

- Backup: `/host/scripts/backup-shared.sh`
- Cleanup: `/host/scripts/cleanup-backups.sh`

**AWS EC2:**

- Backup: `/home/ec2-user/cloud-course/linux-project/scripts/backup-shared.sh`
- Cleanup: `/home/ec2-user/cloud-course/linux-project/scripts/cleanup-backups.sh`

Both jobs redirect standard output and errors to their respective log files.

The EC2 instance uses UTC, so its cron schedule runs at 02:00 UTC and 03:00 UTC, not Germany local time.

## Common operations

The following commands cover routine administrative tasks.

**Check a user's group membership:**

```bash
id kate
```

**Check directory ownership and permissions:**

```bash
ls -ld /shared/*
```

**List available backup archives:**

```bash
sudo ls -lh /shared/backups/
```

**Run a manual backup:**

Local Lima VM:

```bash
sudo bash /host/scripts/backup-shared.sh
```

EC2:

```bash
sudo bash /home/ec2-user/cloud-course/linux-project/scripts/backup-shared.sh
```

**Preview backup cleanup without deleting files:**

Local Lima VM:

```bash
sudo bash /host/scripts/cleanup-backups.sh --preview
```

EC2:

```bash
sudo bash /home/ec2-user/cloud-course/linux-project/scripts/cleanup-backups.sh --preview
```

**Start the user onboarding script:**

Local Lima VM:

```bash
sudo bash /host/scripts/onboard-user.sh
```

EC2:

```bash
sudo bash /home/ec2-user/cloud-course/linux-project/scripts/onboard-user.sh
```

## Self-checks

The project includes verification scripts for each major section.

Run the first four checks inside the local Lima VM from the mounted repository:

**Section 1 – Server foundations**

```bash
bash /host/verify-foundations.sh
```

Checks the required groups, user memberships, directories, permissions, and setup log.

**Section 2 – File management and permissions**

```bash
bash /host/verify-permissions.sh
```

Checks team directory permissions, setgid inheritance, dropbox ownership and sticky-bit behaviour, and sample files.

**Section 3 – User onboarding automation**

```bash
bash /host/verify-onboarding.sh
```

Checks the onboarding script, CSV input, root requirement, help option, dry-run behaviour, user creation, and repeat-run idempotency.

**Section 4 – Backup pipeline**

```bash
bash /host/verify-backup.sh
```

Checks the backup directory, backup and cleanup scripts, archive contents, retention setting, cron entries, log redirection, and cron service.

**Section 6 – EC2 deployment**

Run this check on the EC2 instance from the repository directory:

```bash
cd ~/cloud-course/linux-project
bash verify-ec2.sh
```

Checks the deployed groups, users, shared directories, administrative documents, scripts, CSV roster, cron entries, active cron service, cleanup behaviour, and differences log.

All verification scripts should report successful checks before the corresponding section is considered complete.