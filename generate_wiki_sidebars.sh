#!/bin/bash

# Script to generate _Sidebar.md files for a GitHub wiki
# Usage: ./generate_wiki_sidebars.sh [folder_path]
# If no folder path is provided, the current directory is used
#
# Logic:
# 1. Only create _Sidebar.md if folder has a landing page or subfolders.
# 2. Leaf folders without subfolders do not get a sidebar.
# 3. Every sidebar has a back link to the parent landing page (or Home if none).
# 4. Subfolders are only listed if they have a landing page.
# 5. Pages are listed, excluding _Sidebar.md and landing page itself.
# 6. Hidden folders (like .git) are skipped.

set -euo pipefail

# Function to get page name from filename (remove .md extension)
get_page_name() {
    local filename="$1"
    basename "$filename" .md
}

# Get folder path from argument or use current directory
FOLDER="${1:-.}"

# Skip hidden folders (like .git, .idea)
if [[ $(basename "$FOLDER") == .* ]]; then
    return
fi

# Check if folder exists
if [ ! -d "$FOLDER" ]; then
    echo "Error: Directory '$FOLDER' does not exist"
    exit 1
fi

# Determine if folder has a landing page
LANDING_PAGE="$FOLDER/$(basename "$FOLDER").md"

# Determine if folder has subfolders
SUBFOLDERS=($(find "$FOLDER" -mindepth 1 -maxdepth 1 -type d | sort))

# Only create _Sidebar.md if folder has landing page or subfolders
if [[ -f "$LANDING_PAGE" || ${#SUBFOLDERS[@]} -gt 0 ]]; then

    SIDEBAR="$FOLDER/_Sidebar.md"
    echo "Generating sidebar: $SIDEBAR"

    # Add back link
    if [[ "$FOLDER" == "." ]]; then
        # Root folder
        echo "* [[< Back|Home]]  " > "$SIDEBAR"
    else
        PARENT_FOLDER=$(dirname "$FOLDER")
        PARENT_PAGE="$PARENT_FOLDER/$(basename "$PARENT_FOLDER").md"

        if [[ -f "$PARENT_PAGE" ]]; then
            echo "* [[< Back|$(basename "$PARENT_FOLDER")]]  " > "$SIDEBAR"
        else
            echo "* [[< Back|Home]]  " > "$SIDEBAR"
        fi
    fi

    # Add links for subfolders (only if they have a landing page)
    for dir in "${SUBFOLDERS[@]}"; do
        # Skip hidden folders
        [[ $(basename "$dir") == .* ]] && continue
        SUB_LANDING="$dir/$(basename "$dir").md"
        if [[ -f "$SUB_LANDING" ]]; then
            NAME=$(basename "$dir")
            echo "* [[$NAME]]" >> "$SIDEBAR"
        fi
    done

    # Add links for pages in this folder (excluding _Sidebar.md and landing page)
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
