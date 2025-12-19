#!/bin/bash
# Script to generate _Sidebar.md files for a GitHub wiki
# - Root folder always gets a sidebar
# - Subfolders need a landing page named like the folder
# - Back links navigate to parent landing page if present, otherwise Home
# Usage: ./generate_wiki_sidebars.sh [folder_path]

set -euo pipefail

# Get folder to process, default to current
FOLDER="${1:-.}"
SIDEBAR="$FOLDER/_Sidebar.md"

echo "Processing folder: $FOLDER"

# Define landing page for the folder
LANDING_PAGE="$FOLDER/$(basename "$FOLDER").md"

# Create sidebar if:
# - Root folder
# - Or folder has a landing page
if [[ "$FOLDER" == "." ]] || [[ -f "$LANDING_PAGE" ]]; then

    # Create or truncate sidebar
    echo "" > "$SIDEBAR"

    # Add back link if not root
    if [[ "$FOLDER" != "." ]]; then
        PARENT="$(dirname "$FOLDER")"
        PARENT_NAME="$(basename "$PARENT")"
        PARENT_LANDING="$PARENT/$PARENT_NAME.md"

        # If parent has a landing page, link to it; else link to Home
        if [[ -f "$PARENT_LANDING" ]]; then
            echo "* [[< Back|$PARENT_NAME]]" >> "$SIDEBAR"
        else
            echo "* [[< Back|Home]]" >> "$SIDEBAR"
        fi
        echo "" >> "$SIDEBAR"
    fi

    # Add subfolders that have their own landing page
    for dir in "$FOLDER"/*/; do
        [ -d "$dir" ] || continue
        NAME="$(basename "$dir")"
        if [[ -f "$dir/$NAME.md" ]]; then
            # Use folder-only link, GitHub resolves automatically
            echo "* [[$NAME]]" >> "$SIDEBAR"
        fi
    done

    # Add other pages in this folder, excluding landing page and sidebar
    for file in "$FOLDER"/*.md; do
        [ -f "$file" ] || continue
        PAGE="$(basename "$file" .md)"
        if [[ "$PAGE" != "$(basename "$FOLDER")" && "$PAGE" != "_Sidebar" ]]; then
            echo "* [[$PAGE]]" >> "$SIDEBAR"
        fi
    done

else
    echo "Skipping $FOLDER (no landing page found)"
fi

# Recurse into all subfolders
for dir in "$FOLDER"/*/; do
    [ -d "$dir" ] || continue
    "$0" "$dir"
done
