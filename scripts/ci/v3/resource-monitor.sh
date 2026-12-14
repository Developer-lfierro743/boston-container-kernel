#!/usr/bin/env bash

set -u

INTERVAL="${1:-30}"
START=$(date +%s)

while true; do
    NOW=$(date +%s)
    ELAPSED=$((NOW - START))

    echo "===== BOSTON V3 RESOURCE REPORT ====="
    date -u
    echo "Elapsed: $((ELAPSED / 60))m $((ELAPSED % 60))s"

    echo "--- CPU and load ---"
    nproc
    cat /proc/loadavg

    echo "--- Memory (MiB) ---"
    free -m

    echo "--- Swap ---"
    swapon --show

    echo "--- Storage ---"
    df -h /
    df -i /

    echo "--- Resource pressure ---"
    for resource in memory cpu io; do
        echo "$resource:"
        cat "/proc/pressure/$resource" 2>/dev/null || true
    done

    echo "--- OOM and swap counters ---"
    grep -E '^(oom_kill|pswpin|pswpout|pgmajfault) ' \
        /proc/vmstat

    echo "--- Largest processes ---"
    ps -eo pid,ppid,stat,comm,rss,%cpu \
        --sort=-rss | head -n 10

    echo "--- Build and runner processes ---"
    ps -eo pid,stat,etime,comm,rss,%cpu |
        grep -E 'clang|ld.lld|make|pahole|Runner.Listener|Runner.Worker' ||
        true

    MEM=$(awk '/^MemAvailable:/ {print int($2/1024)}' \
        /proc/meminfo)

    DISK=$(df -BM --output=avail / |
        tail -1 | tr -dc '0-9')

    if (( MEM < 1024 )); then
        echo "::warning::Available memory below 1 GiB"
    fi

    if (( DISK < 8192 )); then
        echo "::warning::Available storage below 8 GiB"
    fi

    echo "BOSTON_V3_HEARTBEAT elapsed=${ELAPSED}s"
    echo "====================================="

    sleep "$INTERVAL"
done
