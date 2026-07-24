#!/bin/bash

# Duplicate Submission Detector and Backup Script

SOURCE_DIR="submissions"
BACKUP_DIR="backup_unique"
REPORT_FILE="report.txt"
ERROR_LOG="errors.log"

mkdir -p "$BACKUP_DIR" 2>> "$ERROR_LOG"

declare -A seen_hashes
processed=0
duplicates=0
backed_up=0

> "$REPORT_FILE"
> "$ERROR_LOG"

for file in "$SOURCE_DIR"/*; do
    if [ -f "$file" ]; then
        processed=$((processed + 1))
        hash=$(md5sum "$file" 2>> "$ERROR_LOG" | awk '{print $1}')

        if [ -z "$hash" ]; then
            echo "Error: could not hash $file" >> "$ERROR_LOG"
            continue
        fi

        if [ -n "${seen_hashes[$hash]}" ]; then
            duplicates=$((duplicates + 1))
            echo "Duplicate found: $file (same as ${seen_hashes[$hash]})" >> "$REPORT_FILE"
        else
            seen_hashes[$hash]="$file"
            cp "$file" "$BACKUP_DIR/" 2>> "$ERROR_LOG"
            backed_up=$((backed_up + 1))
        fi
    fi
done

{
    echo "===== Submission Processing Report ====="
    echo "Files Processed: $processed"
    echo "Duplicates Found: $duplicates"
    echo "Files Backed Up: $backed_up"
} >> "$REPORT_FILE"

echo "Done. See $REPORT_FILE and $ERROR_LOG for details."
