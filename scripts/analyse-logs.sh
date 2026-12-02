#!/bin/bash
# analyse-logs.sh: analyse CloudByte application logs and generate a report.
# Author: Chadi
# Created: 2026-12-02
# Purpose: Count log severities, find the busiest hour, and list CRITICAL entries.
# Usage:   sudo bash analyse-logs.sh

set -eo pipefail
# --- Sudo guard -----------------------------------------------------------

if [ "$EUID" -ne 0 ]; then
    echo "Error: this script must be run as root."
    echo "Try: sudo bash $0 $*"
    exit 1
fi
# --- Config ---------------------------------------------------------------

LOG=/logs/cloudbyte-app.log
REPORT="/logs/reports/log-analysis-$(date +%F_%H-%M-%S).txt"
TOTAL=$(wc -l < "$LOG")
# --- Build report ----------------------------------------------------------

{
    echo "Log analysis report: $LOG"
    echo "Total entries: $TOTAL"
    echo
    echo "=== Count by severity ==="
    awk '{ print $3 }' "$LOG" | sort | uniq -c | sort -rn
    echo
    echo "=== Busiest hour ==="
    awk '{ print $2 }' "$LOG" | cut -c1-2 | sort | uniq -c | sort -rn | head -1
    echo
    echo "=== CRITICAL entries ==="
    grep '\[CRITICAL\]' "$LOG" || echo "(none)"
} | tee "$REPORT"

echo
echo "Report saved to: $REPORT"
