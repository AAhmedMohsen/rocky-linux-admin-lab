#!/bin/bash
# ============================================
# System Health Check Script
# Author: Ahmed Mohsen
# Description: Checks CPU, RAM, Disk, Services
# ============================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Log file
LOGFILE="/var/log/system-health.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

echo "============================================"
echo " System Health Check - $DATE"
echo "============================================"

# CPU Usage
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
echo -e "CPU Usage: ${GREEN}${CPU_USAGE}%${NC}"

# Memory Usage
TOTAL_MEM=$(free -m | awk '/Mem:/ {print $2}')
USED_MEM=$(free -m | awk '/Mem:/ {print $3}')
MEM_PERCENT=$((USED_MEM * 100 / TOTAL_MEM))

if [ $MEM_PERCENT -gt 80 ]; then
  echo -e "Memory Usage: ${RED}${MEM_PERCENT}% - WARNING${NC}"
else
  echo -e "Memory Usage: ${GREEN}${MEM_PERCENT}%${NC}"
fi

# Disk Usage
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | cut -d'%' -f1)
if [ $DISK_USAGE -gt 80 ]; then
  echo -e "Disk Usage: ${RED}${DISK_USAGE}% - WARNING${NC}"
else
  echo -e "Disk Usage: ${GREEN}${DISK_USAGE}%${NC}"
fi

# Check Critical Services
SERVICES=("sshd" "httpd" "firewalld" "prometheus" "grafana-server")
echo ""
echo "Service Status:"
for SERVICE in "${SERVICES[@]}"; do
  if systemctl is-active --quiet $SERVICE; then
    echo -e "  $SERVICE: ${GREEN}RUNNING${NC}"
  else
    echo -e "  $SERVICE: ${RED}STOPPED${NC}"
  fi
done

# Failed Login Attempts
FAILED_LOGINS=$(grep "Failed password" /var/log/secure 2>/dev/null | wc -l)
echo ""
echo -e "Failed Login Attempts: ${YELLOW}${FAILED_LOGINS}${NC}"

# Log the results
echo "$DATE - CPU:${CPU_USAGE}% MEM:${MEM_PERCENT}% DISK:${DISK_USAGE}%" >> $LOGFILE

echo ""
echo "============================================"
echo " Check complete. Log saved to $LOGFILE"
echo "============================================"
