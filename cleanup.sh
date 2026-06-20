#!/bin/bash
################################################
# name: dhaval chavda
# date: 19-06-2026
# the purpose is to cleanup the trash done by previous users, skip the files root owned
# also skip the files which is active or being used and atlast give proper message of delete and skipped files
################################################

#set -x

#!/bin/bash

target=("/tmp" "/var/tmp")
deleted_file=0
skipped_file=0
total_bytes=0

for dir in "${target[@]}"
do
    echo "scanning the directory = $dir"

    find "$dir" -type f -mtime +7 2>/dev/null | while read -r filepath
    do
        owner_uid=$(stat -c '%u' "$filepath" 2>/dev/null || echo "999")
        if [ "$owner_uid" = "0" ]
        then
            echo "skipping root-owned file = $filepath"
            skipped_file=$((skipped_file + 1))
            continue
        fi

        if fuser "$filepath" &>/dev/null
        then
            echo "skipping active file = $filepath"
            skipped_file=$((skipped_file + 1))
            continue
        fi

        file_size=$(stat -c '%s' "$filepath" 2>/dev/null || echo "0")
        if rm -f "$filepath"
        then
            deleted_file=$((deleted_file + 1))
            total_bytes=$((total_bytes + file_size))
            echo "Deleted safe file: $filepath"
        fi

   done
done

freed_mb=$((total_bytes / 1024 / 1024))

echo "=========================================="
echo "Cleaned up $deleted_file files, freeing $freed_mb MB of space."
echo "Skipped $skipped_file files (root-owned or active)."
echo "=========================================="