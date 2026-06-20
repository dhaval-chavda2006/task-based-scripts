# 🖥️ Local Sysadmin Automation Suite

## Task Overview

Managing users and maintaining Linux servers manually becomes repetitive and error-prone as the number of users grows. This project simulates a real-world scenario where a system administrator is responsible for onboarding new contractors, cleaning unnecessary system files safely, and generating daily audit reports for management.

The solution is implemented entirely using **Bash scripting** and is divided into three independent scripts:

1. **provision.sh** – Automated user provisioning
2. **cleanup.sh** – Safe temporary file cleanup
3. **audit.sh** – Daily system audit reporting

The primary goal of this project was to practice Linux administration tasks, shell scripting, file management, user management, logging, and automation techniques commonly used by system administrators and DevOps engineers.

---

# Phase 1: User Provisioning Automation

## Script: `provision.sh`

### Objective

Provision multiple contractor accounts automatically using a CSV file instead of manually running user management commands.

### Input Format

The script accepts a CSV file as a command-line argument.

Example:

```bash
./provision.sh contractors.csv
```

Example CSV:

```csv
username,department
john,development
alice,qa
bob,development
```

### Features Implemented

#### Argument Validation

The script verifies that a CSV file has been provided.

If no argument is supplied:

```bash
Error: CSV file not provided.
```

The script exits with:

```bash
Exit Code: 1
```

---

#### Existing User Detection

Before creating a user, the script checks whether the account already exists.

If found:

* User creation is skipped
* Script continues running
* Warning is logged

Example:

```text
[2026-06-20 10:15:22] WARNING: User john already exists. Skipping.
```

---

#### User Creation

New users are created automatically using:

```bash
useradd
```

This eliminates repetitive manual administration tasks.

---

#### Department Group Management

For every department listed in the CSV:

* The script checks if the department group exists
* Creates it if necessary
* Adds the user to the corresponding group

Example:

```bash
groupadd development
usermod -aG development john
```

---

#### Shared Department Directory

Each user receives a shared directory:

```text
/home/username/shared
```

Ownership is assigned to the department group.

Permissions are configured as:

```bash
2770
```

Permission breakdown:

| Permission | Meaning                         |
| ---------- | ------------------------------- |
| 2          | SGID bit                        |
| 770        | Full access for owner and group |

The SGID bit ensures that files created inside the directory automatically inherit the department group ownership.

---

#### Password Change Enforcement

To improve security, newly created users must change their password during their first login.

Implemented using:

```bash
chage -d 0 username
```

---

#### Audit Logging

Every action is recorded in:

```text
/var/log/provision_audit.log
```

Example log entries:

```text
[2026-06-20 10:10:03] SUCCESS: User alice created in department qa.
[2026-06-20 10:15:22] WARNING: User john already exists. Skipping.
```

This provides traceability and accountability for administrative actions.

---

# Phase 2: Safe Junk Cleanup

## Script: `cleanup.sh`

### Objective

Remove unnecessary files from temporary directories while ensuring that no critical system files are accidentally deleted.

Target directories:

```text
/tmp
/var/tmp
```

---

### Features Implemented

#### Age-Based Cleanup

The script identifies files older than:

```text
7 days
```

using:

```bash
find
```

---

#### Root-Owned File Protection

Files owned by the root user are never deleted.

Example check:

```bash
-owner root
```

This prevents accidental removal of important system files.

---

#### Open File Detection

Files currently being used by active processes are skipped.

Tools used:

```bash
lsof
```

or

```bash
fuser
```

This prevents issues such as:

* Application crashes
* Log corruption
* Service interruptions

---

#### Safe Deletion

Only files that satisfy all conditions are removed:

✔ Older than 7 days

✔ Not owned by root

✔ Not currently in use

---

#### Cleanup Summary

After execution, a concise summary is displayed.

Example:

```text
Cleaned up 154 files, freeing 82 MB of space.
Skipped 12 root-owned files.
```

This provides immediate feedback about storage recovery.

---

# Phase 3: Daily Audit Reporting

## Script: `audit.sh`

### Objective

Generate a professional daily system report for management and administrators.

Output format:

```text
audit_YYYY-MM-DD.txt
```

Example:

```text
audit_2026-06-20.txt
```

---

## Report Sections

### 1. Top 5 Users by Disk Usage

The script scans the `/home` directory and identifies the largest consumers of disk space.

Tools used:

```bash
du
sort
head
```

Example output:

```text
1. john     4.2G
2. alice    3.8G
3. bob      2.6G
4. david    1.9G
5. sara     1.5G
```

---

### 2. Inactive Users

Users who have not logged in during the last 30 days are identified using:

```bash
lastlog
```

Example:

```text
Inactive Users (>30 days)

guest1
contractor2
intern3
```

This helps administrators detect dormant accounts.

---

### 3. System Memory Usage

Current memory statistics are collected.

Example:

```text
Memory Usage

Used Memory: 4.8 GB
Available Memory: 11.2 GB
```

---

### 4. System Load Average

Current system load is included.

Example:

```text
Load Average

0.35 0.41 0.52
```

This provides a quick overview of system health.

---

## Sample Report Layout

```text
===================================================
           DAILY SYSTEM AUDIT REPORT
===================================================

Date: 2026-06-20

---------------------------------------------------
TOP 5 HOME DIRECTORY USERS
---------------------------------------------------

john     4.2G
alice    3.8G
bob      2.6G
david    1.9G
sara     1.5G

---------------------------------------------------
INACTIVE USERS (>30 DAYS)
---------------------------------------------------

guest1
contractor2

---------------------------------------------------
MEMORY USAGE
---------------------------------------------------

Used Memory      : 4.8 GB
Available Memory : 11.2 GB

---------------------------------------------------
LOAD AVERAGE
---------------------------------------------------

0.35 0.41 0.52

===================================================
END OF REPORT
===================================================
```

---

# Commands Used

* Bash Shell Scripting
* Linux User Management Commands
* useradd
* groupadd
* usermod
* chage
* find
* du
* sort
* awk
* lastlog
* lsof / fuser
* cron (optional scheduling)

---

# Key Learning Outcomes

Through this project I gained practical experience in:

* Linux user and group administration
* Bash scripting best practices
* Input validation and error handling
* Logging and audit trail creation
* Safe file cleanup strategies
* System monitoring and reporting
* Automation of repetitive administrative tasks
* Building scripts that prioritize reliability and security

This project closely resembles real-world responsibilities handled by Linux System Administrators, DevOps Engineers, and Infrastructure Engineers, making it an excellent hands-on exercise for learning server automation.
