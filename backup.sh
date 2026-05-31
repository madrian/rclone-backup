#!/usr/bin/env bash
# Backup Script for Google Drive using rclone
#
# Author: madrian
# GitHub: https://github.com/madrian/rclone-backup

set -euo pipefail

# Folder configuration
# Add / Remove source folders to backup using absolute path.
SOURCE_FOLDERS=(
  "/home/adrian/sample"
  "/home/adrian/sample2"
  "/home/adrian/sample3"
)

# Adjust these paths to match your rclone remote configuration.
# The source folders will be copied/sync under the target parent folder.
# The versioned copies of deleted/updated files will be stored under the archive parent folder.
TARGET_PARENT="gdrive:/sample"
ARCHIVE_PARENT="gdrive:/sample-archive/deleted"

# End of folder configuration

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${SCRIPT_DIR}/out"
IGNORE_FILE="${SCRIPT_DIR}/rclone-ignore.txt"
BACKUP_DATE=$(date +"%Y-%m-%d")
BACKUP_TIME=$(date +"%H%M%S")
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
LOG_FILE="${LOG_DIR}/backup_${TIMESTAMP}.log"

mkdir -p "$LOG_DIR"
exec > "$LOG_FILE" 2>&1

echo "========================================================="
echo " Starting Backup Sync: $(date)"
echo "========================================================="

for SRC in "${SOURCE_FOLDERS[@]}"; do
  FOLDER_NAME=$(basename "$SRC")
  
  echo "---------------------------------------------------------"
  echo "Processing:  ${FOLDER_NAME}"
  echo "Source:      ${SRC}/"
  echo "Destination: ${TARGET_PARENT}/${FOLDER_NAME}/"
  echo "Archive:     ${ARCHIVE_PARENT}/${FOLDER_NAME}/${BACKUP_DATE}/"
  echo "---------------------------------------------------------"

  if [ ! -d "$SRC" ]; then
    echo "Source directory '${SRC}' not found. Skipping..."
    continue
  fi

  # Adjust these settings for performance tuning
  CHECKERS=4
  TRANSFERS=2
  CHUNK_SIZE="32M"
  TPS_LIMIT=8

  rclone sync \
    "${SRC}/" \
    "${TARGET_PARENT}/${FOLDER_NAME}/" \
    --create-empty-src-dirs \
    --checkers="${CHECKERS}" \
    --transfers="${TRANSFERS}" \
    --tpslimit="${TPS_LIMIT}" \
    --fast-list \
    --drive-chunk-size="${CHUNK_SIZE}" \
    --exclude-from "$IGNORE_FILE" \
    --delete-excluded \
    --backup-dir "${ARCHIVE_PARENT}/${FOLDER_NAME}/${BACKUP_DATE}" \
    --suffix "_${BACKUP_TIME}" \
    -v
done

echo "========================================================="
echo " Backup Finished Successfully: $(date)"
echo "========================================================="