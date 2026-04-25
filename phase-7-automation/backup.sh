#!/bin/bash
# ============================================
# Automated Backup Script
# Author: Ahmed Mohsen
# Description: Backs up important directories
# ============================================

# Configuration
BACKUP_DIR="/mnt/backup"
SOURCE_DIRS=("/etc" "/home" "/company")
DATE=$(date '+%Y-%m-%d_%H-%M-%S')
BACKUP_NAME="backup_$DATE.tar.gz"
LOGFILE="/var/log/backup.log"
RETENTION_DAYS=7

echo "Starting backup - $DATE"

# Create backup directory if not exists
mkdir -p $BACKUP_DIR

# Create the backup
tar -czf $BACKUP_DIR/$BACKUP_NAME ${SOURCE_DIRS[@]} 2>/dev/null

# Check if backup was successful
if [ $? -eq 0 ]; then
  SIZE=$(du -sh $BACKUP_DIR/$BACKUP_NAME | cut -f1)
  echo "$(date) - SUCCESS - $BACKUP_NAME - Size: $SIZE" >> $LOGFILE
  echo "Backup successful: $BACKUP_NAME ($SIZE)"
else
  echo "$(date) - FAILED - $BACKUP_NAME" >> $LOGFILE
  echo "Backup FAILED!"
  exit 1
fi

# Delete backups older than retention period
find $BACKUP_DIR -name "backup_*.tar.gz" -mtime +$RETENTION_DAYS -delete
echo "Old backups cleaned up (older than $RETENTION_DAYS days)"

# Show all current backups
echo ""
echo "Current backups:"
ls -lh $BACKUP_DIR/backup_*.tar.gz 2>/dev/null

echo "Backup log: $LOGFILE"
