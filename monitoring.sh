#!/bin/bash

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

print_header() {
    echo "========================================="
    echo " Hardware Monitor - $TIMESTAMP"
    echo "========================================="
}

cpu_load() {
    load=$(uptime | awk -F'load average:' '{print $2}' | sed 's/^ //')
    echo "CPU Load (1/5/15 min): $load"
}

memory_usage() {
    echo "Memory Usage:"
    free -h | awk 'NR==1{print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6} NR==2{print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6}'
}

disk_usage() {
    echo "Disk Usage:"
    df -h | grep -E '^/dev/'
}

network_io() {
    echo "Network I/O (bytes received/transmitted):"
    awk 'NR>2 {print $1 ": RX=" $2 " TX=" $10}' /proc/net/dev | column -t
}

temperature() {
    if command -v sensors &> /dev/null; then
        echo "Temperatures:"
        sensors | grep -E 'Core|temp' | head -5
    else
        echo "Temperature: lm-sensors not installed"
    fi
}


top_processes() {
    echo "Top 5 Processes by CPU%:"
    ps -eo pid,comm,%cpu --sort=-%cpu | head -6
}

monitor() {
    print_header
    cpu_load
    echo ""
    memory_usage
    echo ""
    disk_usage
    echo ""
    network_io
    echo ""
    temperature
    echo ""
    top_processes
    echo "========================================="
}

if [ -n "$1" ] && [ "$1" -gt 0 ] 2>/dev/null; then
    INTERVAL=$1
    echo "Monitoring every $INTERVAL seconds. Press Ctrl+C to stop."
    while true; do
        TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
        monitor
        echo ""
        sleep $INTERVAL
    done
else
    monitor
fi
