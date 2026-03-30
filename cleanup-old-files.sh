#!/bin/bash

# Configuration
TARGET_DIR="/opt/res/emea"
OUTPUT_LIST="./old_files_$(date +%Y%m%d_%H%M%S).txt"
LOG_FILE="./cleanup_$(date +%Y%m%d_%H%M%S).log"
DAYS_INACTIVE=180  # Approximately 6 months

# Function to log messages
log_message() {
    local message="$1"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $message" | tee -a "$LOG_FILE"
}

# Check if target directory exists
if [[ ! -d "$TARGET_DIR" ]]; then
    log_message "ERROR: Target directory $TARGET_DIR does not exist"
    exit 1
fi

log_message "Starting cleanup process for directory: $TARGET_DIR"
log_message "Looking for files not accessed in the last $DAYS_INACTIVE days"
log_message "Output list file: $OUTPUT_LIST"
log_message "Log file: $LOG_FILE"
log_message "---"

# Find files (not directories) not accessed for over 6 months
# Using -atime for access time
log_message "Scanning for old files..."

find "$TARGET_DIR" -type f -atime +$DAYS_INACTIVE > "$OUTPUT_LIST" 2>/dev/null

# Check if any files were found
if [[ ! -s "$OUTPUT_LIST" ]]; then
    log_message "No files found that haven't been accessed in the last $DAYS_INACTIVE days"
    rm -f "$OUTPUT_LIST"
    log_message "Cleanup process completed - nothing to remove"
    exit 0
fi

FILE_COUNT=$(wc -l < "$OUTPUT_LIST")
log_message "Found $FILE_COUNT files that haven't been accessed in the last $DAYS_INACTIVE days"
log_message "Full list saved to: $OUTPUT_LIST"
log_message "---"
log_message "Starting removal process..."

# Remove files one by one with logging
DELETED_COUNT=0
FAILED_COUNT=0

while IFS= read -r file; do
    if [[ -f "$file" ]]; then
        if rm -f "$file" 2>/dev/null; then
            log_message "DELETED: $file"
            ((DELETED_COUNT++))
        else
            log_message "FAILED: $file (permission denied or other error)"
            ((FAILED_COUNT++))
        fi
    else
        log_message "SKIPPED: $file (no longer exists or not a regular file)"
    fi
done < "$OUTPUT_LIST"

log_message "---"
log_message "Cleanup process completed"
log_message "Total files processed: $FILE_COUNT"
log_message "Successfully deleted: $DELETED_COUNT"
log_message "Failed to delete: $FAILED_COUNT"

exit 0
