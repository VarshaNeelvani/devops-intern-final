#!/usr/bin/env bash

set -euo pipefail

#Display current user information
echo "===== SYSTEM INFORMATION ====="
echo "Current User: $(id -un)"
echo "Effective UID: $(id -u)"

#Display hostname and kernel information
echo
echo "===== HOST INFORMATION ====="
echo "Hostname: $(hostname)"
echo "Kernel Release: $(uname -r)"

#Display current date and time
echo
echo "===== DATE AND TIME ====="
date --iso-8601=seconds

#Display disk usage
echo
echo "===== DISK USAGE ====="
df -h /

#Display memory usage
echo
echo "===== MEMORY USAGE ====="
free -h

#Display Docker daemon status
echo
echo "===== DOCKER STATUS ====="
if docker info >/dev/null 2>&1; then
	echo "Docker daemon is running."
else
	echo "Docker daemon is not running or is unavailable."
fi


