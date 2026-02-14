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

