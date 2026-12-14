#!/usr/bin/env bash

set -Eeuo pipefail

CPU_COUNT=$(nproc)
RAM_MIB=$(awk '/^MemTotal:/ {print int($2/1024)}' /proc/meminfo)
DISK_MIB=$(df -BM --output=avail / | tail -1 | tr -dc '0-9')
SWAP_MIB=$(awk '/^SwapTotal:/ {print int($2/1024)}' /proc/meminfo)

RESERVE_MIB=45056
TARGET_SWAP_MIB=16384

JOBS=$((RAM_MIB / 3072))

(( JOBS >= 1 )) || JOBS=1
(( JOBS <= CPU_COUNT )) || JOBS=$CPU_COUNT
(( JOBS <= 8 )) || JOBS=8

LINK_THREADS=1

if (( RAM_MIB >= 24576 )); then
    LINK_THREADS=2
fi

echo "===== BOSTON V3 RESOURCE ENGINE ====="
echo "CPU cores: $CPU_COUNT"
echo "Physical RAM: ${RAM_MIB} MiB"
echo "Available storage: ${DISK_MIB} MiB"
echo "Existing swap: ${SWAP_MIB} MiB"
echo "Compilation jobs: $JOBS"
echo "Linker threads: $LINK_THREADS"

if (( DISK_MIB < RESERVE_MIB )); then
    echo "ERROR: Insufficient build storage"
    exit 1
fi

ADD_SWAP=$((TARGET_SWAP_MIB - SWAP_MIB))
MAX_SWAP=$((DISK_MIB - RESERVE_MIB))

(( ADD_SWAP <= MAX_SWAP )) || ADD_SWAP=$MAX_SWAP

if (( ADD_SWAP >= 1024 )); then
    sudo fallocate -l "${ADD_SWAP}M" /swapfile-boston-v3
    sudo chmod 600 /swapfile-boston-v3
    sudo mkswap /swapfile-boston-v3
    sudo swapon /swapfile-boston-v3
fi

sudo sysctl -w vm.swappiness=20

{
    echo "BOSTON_JOBS=$JOBS"
    echo "BOSTON_LINK_THREADS=$LINK_THREADS"
} >> "${GITHUB_ENV:?GitHub Actions environment required}"

free -h
df -h /
swapon --show

echo BOSTON_V3_RESOURCES_READY
