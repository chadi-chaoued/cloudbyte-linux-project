# CloudByte Solutions, Linux Server Project

A multi-user Linux server for a 12-person startup, built on Amazon Linux 2023 and deployed to AWS EC2. The project includes user and group administration, permission-controlled shared storage, and Bash tools that automate user onboarding, backups, log analysis, and system health reporting.

## Skills demonstrated

- Linux user and group administration; permissions and least-privilege design
- Bash scripting and automation: onboarding, offboarding, backups, and log analysis
- Scheduling tasks with cron and managing log files
- Deploying and operating a remote Linux server over SSH on AWS EC2
- System monitoring, health reporting, and basic alerting

## Repository layout

```text
linux-project/
├── README.md
├── data/
│   ├── cloudbyte-users.csv
│   └── new-hires.csv
├── docs/
│   ├── aliases/
│   │   └── zz-cloudbyte-aliases.sh
│   ├── cron/
│   │   └── cloudbyte-disk-usage
│   ├── differences-log.txt
│   ├── permissions-test-report.md
│   ├── server-handbook.md
│   ├── server-setup-log.txt
│   └── sudoers/
│       └── cloudbyte-admins
├── scripts/
│   ├── analyse-logs.sh
│   ├── backup-shared.sh
│   ├── cleanup-backups.sh
│   ├── disk-usage-tracker.sh
│   ├── log-generator.sh
│   ├── offboard-user.sh
│   ├── onboard-user.sh
│   └── system-health.sh
├── verify-*.sh
└── lima-al2023.yaml

## Section 1: Server Foundations

Established the Linux server foundation for a 12-person startup by creating
four functional groups, twelve user accounts, and a structured shared-storage
directory tree. Configured group-based access permissions to control access
to team and administrative files.

### Groups and users

| Group | Members |
|---|---|
| `engineering` | alice, bob, carol, dave |
| `marketing` | emma, frank, grace |
| `operations` | henry, iris, jack, kate, leo |
| `admins` | kate, leo |

### Directory structure

| Path | Group | Mode |
|---|---|---|
| `/shared/engineering` | engineering | `770` |
| `/shared/marketing` | marketing | `770` |
| `/shared/operations` | operations | `770` |
| `/shared/company-docs` | admins | `775` |
| `/logs/reports` | admins | `775` |

### Verification

`verify-foundations.sh` checks the groups, users, directories and setup
log in one go. Run it on the VM with:

```bash
# Track 1 (Vagrant): repo is mounted at /vagrant
bash /vagrant/verify-foundations.sh

# Track 2 (Lima): repo is mounted at /host inside the VM
bash /host/verify-foundations.sh
```

## Section 2: File Management and Permissions

Hardened the team folders and added a shared dropbox. Setgid makes team
ownership reliable; the sticky bit makes the dropbox tamper-resistant.

A permissions test report records what was attempted and what happened.

### Updated directory modes

| Path | Owner:Group | Mode | What's special |
|---|---|---|---|
| `/shared/engineering` | `root:engineering` | `2770` | setgid set |
| `/shared/marketing` | `root:marketing` | `2770` | setgid set |
| `/shared/operations` | `root:operations` | `2770` | setgid set |
| `/shared/dropbox` | `root:admins` | `1773` | sticky bit; others can write but not list |

### Verification

`verify-permissions.sh` checks the team folders, the dropbox, the sample
files, and setgid propagation. Run it on the VM with:

```bash
# Track 1 (Vagrant): repo is mounted at /vagrant
bash /vagrant/verify-permissions.sh

# Track 2 (Lima): repo is mounted at /host inside the VM
bash /host/verify-permissions.sh
```

## Section 3: User Onboarding Automation

Automated user onboarding with `scripts/onboard-user.sh`, supporting both
interactive user creation and CSV-based processing of new hires. The script
validates input, handles existing accounts safely, and provides a `--dry-run`
mode to preview actions without creating user accounts.

### Script flags

| Flag | Purpose |
|---|---|
| `--csv PATH` | Read users from a CSV (`username,group,fullname`) |
| `--dry-run` | Print intended actions without creating anything |
| `-h`, `--help` | Print the Usage block from the script header |

A sample CSV ships at `data/new-hires.csv` for repeat runs and
idempotency checks.

### Verification

`verify-onboarding.sh` walks the script and the CSV end-to-end and
prints a ✅ or ❌ for each requirement. Run it on the VM with:

```bash
# Track 1 (Vagrant): repo is mounted at /vagrant
bash /vagrant/verify-onboarding.sh

# Track 2 (Lima): repo is mounted at /host inside the VM
bash /host/verify-onboarding.sh
```

## Section 4: Backup Automation

Implemented automated backup and retention for the shared team directories.
`scripts/backup-shared.sh` creates date-stamped compressed archives of
`/shared`, while `scripts/cleanup-backups.sh` removes archives older than
seven days. Both scripts are scheduled through root's cron, and the cleanup
script includes a `--preview` mode to review deletions before execution.

### Schedule

| Script                       | Schedule    | Log file                         |
|------------------------------|-------------|----------------------------------|
| `scripts/backup-shared.sh`   | `0 2 * * *` | `/var/log/cloudbyte-backup.log`  |
| `scripts/cleanup-backups.sh` | `0 3 * * 0` | `/var/log/cloudbyte-cleanup.log` |

### Verification

`verify-backup.sh` walks the backup directory, both scripts, and the
crontab in one go and prints a ✅ or ❌ for each requirement. Run it on
the VM with:

    # Vagrant: repo is mounted at /vagrant
    bash /vagrant/verify-backup.sh

    # Lima: repo is mounted at /host inside the VM
    bash /host/verify-backup.sh

## Section 5: Catch-up and Polish

Expanded the Linux server administration project with additional tools
and configuration for day-to-day operations. Documented the system in
`docs/server-handbook.md`, a practical runbook covering the CloudByte
environment and its administration tasks.

Four extensions were added to the existing system:

- **Custom aliases:** `docs/aliases/zz-cloudbyte-aliases.sh`
- **Disk usage tracker:** `scripts/disk-usage-tracker.sh`, scheduled through `docs/cron/cloudbyte-disk-usage`
- **User offboarding:** `scripts/offboard-user.sh`
- **Admin sudo access:** `docs/sudoers/cloudbyte-admins`

These additions extend the local server with reusable shell shortcuts, disk-usage monitoring, automated user offboarding, and sudo privileges for the `admins` group.


## Section 6: EC2 Deployment

Deployed the CloudByte Linux server to an AWS EC2 `t3.micro` instance
running Amazon Linux 2023. Recreated the four groups, twelve user accounts,
and the complete `/shared/` directory structure, including the additional
`admins` group membership for kate and leo. Transferred the required
documentation and scripts using `scp`, restored the backup and cleanup
cron jobs with paths suited to EC2, and documented the differences
between the local VM and the cloud deployment.

Files added this section:
- `verify-ec2.sh`: runs on EC2, checks the whole deployment from scratch.
- `data/cloudbyte-users.csv`: the twelve-staffer production roster.
- `docs/differences-log.txt`: local-VM-versus-EC2 reflection.

## Section 7: Log Analysis Tools

Implemented log generation and analysis tools on the AWS EC2 server.
`scripts/log-generator.sh` creates synthetic application logs at
`/logs/cloudbyte-app.log`, using weighted severity levels distributed
throughout the day. `scripts/analyse-logs.sh` processes these logs and
generates timestamped reports under `/logs/reports/`, including severity
counts, the busiest hour, and all CRITICAL entries. Scheduled the analysis
to run hourly through cron and added `verify-logs.sh` to validate the setup.

## Section 8: System Health Dashboard

Implemented a system health monitoring script on the AWS EC2 server.
`scripts/system-health.sh` collects uptime and load, memory and disk usage,
top CPU-consuming processes, the status of `crond` and `sshd`, and logged-in
users. It generates timestamped reports under `/logs/health-reports/`,
raises alerts for high disk usage, zombie processes, and unavailable
monitored services, and archives reports older than seven days. Scheduled
the script to run every two hours through cron and added `verify-health.sh`
to validate the setup.
