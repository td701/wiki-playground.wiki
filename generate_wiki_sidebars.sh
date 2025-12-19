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

# Helper function to convert file path to wiki link format
get_wiki_link() {
    local filepath="$1"
    # Remove leading ./
    filepath="${filepath#./}"
    # Remove .md extension
    filepath="${filepath%.md}"
    # Replace / with -
    echo "${filepath//\//-}"
}

# Get folder path from argument or use current directory
FOLDER="${1:-.}"

# Skip hidden folders (but never skip root ".")
if [[ "$FOLDER" != "." ]] && [[ "$(basename "$FOLDER")" == .* ]]; then
    exit 0
fi

[[ ! -d "$FOLDER" ]] && exit 0

# Determine if folder has a landing page (always Home.md)
LANDING_PAGE="$FOLDER/Home.md"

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
        # Back link points to parent folder's landing page (Home.md)
        PARENT_FOLDER=$(dirname "$FOLDER")
        PARENT_LANDING="$PARENT_FOLDER/Home.md"
        if [[ -f "$PARENT_LANDING" ]]; then
            if [[ "$PARENT_FOLDER" == "." ]]; then
                echo "* [[< Back|Home]]  " > "$SIDEBAR"
            else
                PARENT_LINK=$(get_wiki_link "$PARENT_LANDING")
                echo "* [[< Back|$PARENT_LINK]]  " > "$SIDEBAR"
            fi
        else
            echo "* [[< Back|Home]]  " > "$SIDEBAR"
        fi
    fi

    # Landing page first (displayed as "Home")
    if [[ -f "$LANDING_PAGE" ]]; then
        if [[ "$FOLDER" == "." ]]; then
            echo "* [[Home]]" >> "$SIDEBAR"
        else
            WIKI_LINK=$(get_wiki_link "$FOLDER/Home.md")
            echo "* [[$WIKI_LINK]]" >> "$SIDEBAR"
        fi
    fi

    # Subfolder links (only if subfolder has a landing page)
    for dir in "${SUBFOLDERS[@]}"; do
        SUB_LANDING="$dir/Home.md"
        if [[ -f "$SUB_LANDING" ]]; then
            WIKI_LINK=$(get_wiki_link "$SUB_LANDING")
            echo "* [[$WIKI_LINK]]" >> "$SIDEBAR"
        fi
    done

    # Other pages in this folder (excluding Home.md and _Sidebar.md)
    for file in "$FOLDER"/*.md; do
        [[ -f "$file" ]] || continue
        [[ "$(basename "$file")" == "_Sidebar.md" ]] && continue
        [[ "$(basename "$file")" == "Home.md" ]] && continue
        WIKI_LINK=$(get_wiki_link "$file")
        echo "* [[$WIKI_LINK]]" >> "$SIDEBAR"
    done

    # Recursive call for subfolders
    for dir in "${SUBFOLDERS[@]}"; do
        "$0" "$dir"
    done
fi
