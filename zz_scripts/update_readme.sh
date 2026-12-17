#!/usr/bin/env bash
set -e

# Automatically jump to the repository root (parent of zz_scripts)
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
README="$REPO_ROOT/README.md"

cd "$REPO_ROOT"

{
    echo "# Recipes"
    echo ""
    echo "Overview of all recipes in this repository:"
    echo ""

    # Find all top-level directories, ignoring hidden ones (.git) and zz_scripts
    find . -mindepth 1 -maxdepth 1 -type d ! -name ".*" ! -name "zz_scripts" | sort | while read -r dir; do
        category="${dir#./}"

        # Warn if the directory name has spaces or non-safe characters
        if [[ "$category" =~ [^A-Za-z0-9_-] ]]; then
            echo "Warning: folder '$category' contains spaces or special characters (avoid spaces in names)." >&2
        fi

        # Capitalize first letter for the heading (e.g., "dessert" -> "Dessert")
        heading="$(tr '[:lower:]' '[:upper:]' <<< "${category:0:1}")${category:1}"

        echo "## $heading"
        echo ""

        # Find all .md files inside the category
        recipes=$(find "$dir" -type f -name "*.md" | sort)

        if [ -z "$recipes" ]; then
            echo "*No recipes yet.*"
        else
            echo "$recipes" | while read -r file; do
                rel_path="${file#./}"
                base_name="$(basename "$file" .md)"

                # Warn if the recipe filename has spaces or non-safe characters
                if [[ "$base_name" =~ [^A-Za-z0-9_-] ]]; then
                    echo "Warning: file '$rel_path' contains spaces or special characters (avoid spaces in names)." >&2
                fi

                # Grab the first '# Title' from the markdown file
                title=$(grep -m 1 '^# ' "$file" | sed 's/^# //')

                # Fallback to filename (formatted nicely) if no '# ' heading exists
                if [ -z "$title" ]; then
                    title=$(echo "$base_name" | tr '_' ' ')
                fi

                echo "- [$title]($rel_path)"
            done
        fi
        echo ""
    done
} > "$README"

echo "Updated $README"
