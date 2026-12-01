#!/bin/bash
# Author: Chadi
# Created: 2026-12-01
# Purpose: Track disk usage for CloudByte teams.
# Usage: sudo ./scripts/disk-usage-tracker.sh

set -eo pipefail

if [[ "$EUID" -ne 0 ]]; then
    echo "Error: This script must be run as root. Use sudo."
    exit 1
fi
CSV_FILE="/shared/company-docs/disk-usage.csv"
timestamp=$(date '+%Y-%m-%d %H:%M:%S')
engineering=$(du -sb /shared/engineering | cut -f 1)
marketing=$(du -sb /shared/marketing | cut -f 1)
operations=$(du -sb /shared/operations | cut -f 1)
total=$((engineering + marketing + operations))
if [[ ! -f "$CSV_FILE" ]]; then
    echo "timestamp,engineering,marketing,operations,total" > "$CSV_FILE"
fi
echo "$timestamp,$engineering,$marketing,$operations,$total" >> "$CSV_FILE"