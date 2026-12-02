#!/bin/bash

# offboard-user.sh: CloudByte Solutions user offboarding automation

# Author: Chadi

# Created: 2026-12-02

# Purpose: Archive a user's home directory, delete their account, and remove their home directory.

# Usage: sudo bash offboard-user.sh

set -eo pipefail

# --- Sudo guard -----------------------------------------------------------

if [ "$EUID" -ne 0 ]; then
    echo "Error: this script must be run as root."
    echo "Try: sudo bash $0 $*"
    exit 1
fi

# --- Confirm function -----------------------------------------------------

confirm() {
    local prompt="$1"
    local reply
    read -rp "$prompt " reply
    if [ "$reply" = "y" ] || [ "$reply" = "Y" ] || [ "$reply" = "yes" ] || [ "$reply" = "Yes" ]; then
        return 0
    else
        return 1
    fi
}
# --- Ask for username -----------------------------------------------------

read -rp "Username: " username

# --- Validate user -------------------------------------------------------

if ! id "$username" >/dev/null 2>&1; then
    echo "Error: user '$username' does not exist."
    exit 1
fi

# --- Confirm offboarding --------------------------------------------------

if confirm "Offboard user $username?"; then
    echo "Starting offboarding for $username..."
else
    echo "Cancelled."
    exit 0
fi

# --- Step 1: Archive home directory --------------------------------------

archive="/shared/backups/offboarded-users/${username}-$(date +%F).tar.gz"

tar -czf "$archive" -C /home "$username"

# --- Step 2: Delete user account -----------------------------------------

userdel "$username"

# --- Step 3: Remove home directory ---------------------------------------

rm -rf "/home/$username"

echo "Offboarding completed for $username."
