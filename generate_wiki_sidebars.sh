#!/bin/bash

# Script to generate _Sidebar.md files for a GitHub wiki
# Usage: ./generate_wiki_sidebars.sh [folder_path]
# If no folder path is provided, the current directory is used

set -euo pipefail

# Function to get the page name from filename (remove .md)
get_page_name() {
    local filename="$1"
    basename "$filename" .md
}

# Get folder path from argument or use current directory
FOLDER="${1:-.}"

# Skip hidden folders (but never skip root ".")
if [[ "$FOLDER" != "." ]] && [[ "$(basename "$FOLDER")" == .* ]]; then
    exit 0
fi

[[ ! -d "$FOLDER" ]] && exit 0

# Determine if folder has a landing page (folder name matches a markdown file)
LANDING_PAGE="$FOLDER/$(basename "$FOLDER").md"

# Get subfolders (excluding hidden)
mapfile -t SUBFOLDERS < <(find "$FOLDER" -mindepth 1 -maxdepth 1 -type d ! -name ".*" | sort)

# Only create _Sidebar.md if folder has a landing page or subfolders
if [[ -f "$LANDING_PAGE" || ${#SUBFOLDERS[@]} -gt 0 ]]; then
    SIDEBAR="$FOLDER/_Sidebar.md"
    echo "Generating sidebar: $SIDEBAR"

    # Back link
    if [[ "$FOLDER" == "." ]]; then
        # Root folder points to Home
        echo "* [[< Back|Home]]  " > "$SIDEBAR"
    else
        # Back link points to parent folder's landing page
        PARENT_FOLDER=$(dirname "$FOLDER")
        PARENT_FOLDER_NAME=$(basename "$PARENT_FOLDER")
        PARENT_LANDING="$PARENT_FOLDER/$PARENT_FOLDER_NAME.md"
        if [[ -f "$PARENT_LANDING" ]]; then
            echo "* [[< Back|$PARENT_FOLDER_NAME]]  " > "$SIDEBAR"
        else
            echo "* [[< Back|Home]]  " > "$SIDEBAR"
        fi
    fi

    # Landing page first (displayed as "Home")
    if [[ -f "$LANDING_PAGE" ]]; then
        CURRENT_FOLDER_NAME=$(basename "$FOLDER")
        echo "* [[Home|$CURRENT_FOLDER_NAME]]" >> "$SIDEBAR"
    fi

    # Subfolder links (only if subfolder has a landing page)
    for dir in "${SUBFOLDERS[@]}"; do
        SUB_LANDING="$dir/$(basename "$dir").md"
        if [[ -f "$SUB_LANDING" ]]; then
            NAME=$(basename "$dir")
            echo "* [[$NAME]]" >> "$SIDEBAR"
        fi
    done

    # Other pages in this folder (excluding landing page and _Sidebar.md)
    for file in "$FOLDER"/*.md; do
        [[ -f "$file" ]] || continue
        [[ "$(basename "$file")" == "_Sidebar.md" ]] && continue
        [[ "$(basename "$file")" == "$(basename "$FOLDER").md" ]] && continue
        NAME=$(basename "$file" .md)
        echo "* [[$NAME]]" >> "$SIDEBAR"
    done

    # Recursive call for subfolders
    for dir in "${SUBFOLDERS[@]}"; do
        "$0" "$dir"
    done
fi
