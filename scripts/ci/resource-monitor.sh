#!/usr/bin/env bash

set -u

INTERVAL="${1:-30}"

while true; do
    echo "===== BOSTON RESOURCE REPORT ====="
    date -u

    echo "--- Memory (MiB) ---"
    free -m

    echo "--- Swap ---"
    swapon --show

    echo "--- Disk ---"
    df -h /

    echo "--- Pressure ---"
    for resource in memory cpu io; do
        echo "$resource:"
        cat "/proc/pressure/$resource" 2>/dev/null || true
    done

    echo "--- OOM and swap counters ---"
    grep -E '^(oom_kill|pswpin|pswpout|pgmajfault) ' \
        /proc/vmstat

    echo "--- Largest processes ---"
    ps -eo pid,ppid,stat,comm,rss,%cpu \
        --sort=-rss | head -n 8

    echo "=================================="

    sleep "$INTERVAL"
done
