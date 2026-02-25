#!/usr/bin/env bash
#
# build.sh - Build the QuizMe module repository
#
# Packages each module in modules/ into a distributable zip and generates
# dist/index.json for the iOS app's Browse tab.
#
# Usage:
#   ./build.sh                                          # production (default GitHub Pages URL)
#   BASE_URL="http://localhost:8000" ./build.sh         # local testing
#
# Requirements: jq, zip

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULES_DIR="$SCRIPT_DIR/modules"
DIST_DIR="$SCRIPT_DIR/dist"
BASE_URL="${BASE_URL:-https://ashdevfr.github.io/QuizMe-Modules}"

# Remove trailing slash from BASE_URL if present
BASE_URL="${BASE_URL%/}"

# Verify jq is available
if ! command -v jq &>/dev/null; then
    echo "Error: jq is required but not installed." >&2
    echo "  macOS:  brew install jq" >&2
    echo "  Linux:  apt-get install jq" >&2
    exit 1
fi

# Verify zip is available
if ! command -v zip &>/dev/null; then
    echo "Error: zip is required but not installed." >&2
    exit 1
fi

# Clean and create dist directories
rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR/modules"

# Collect module entries as a JSON array
MODULE_ENTRIES="[]"
MODULE_COUNT=0

for module_dir in "$MODULES_DIR"/*/; do
    # Skip if not a directory
    [ -d "$module_dir" ] || continue

    module_name="$(basename "$module_dir")"

    echo "Processing module: $module_name"

    # Validate required files exist
    for required_file in module.json questions.json knowledge.json; do
        if [ ! -f "$module_dir/$required_file" ]; then
            echo "Error: $module_name is missing $required_file" >&2
            exit 1
        fi
    done

    # Validate module.json parses correctly
    if ! jq empty "$module_dir/module.json" 2>/dev/null; then
        echo "Error: $module_name/module.json is not valid JSON" >&2
        exit 1
    fi

    # Validate questions.json parses correctly
    if ! jq empty "$module_dir/questions.json" 2>/dev/null; then
        echo "Error: $module_name/questions.json is not valid JSON" >&2
        exit 1
    fi

    # Validate knowledge.json parses correctly
    if ! jq empty "$module_dir/knowledge.json" 2>/dev/null; then
        echo "Error: $module_name/knowledge.json is not valid JSON" >&2
        exit 1
    fi

    # Extract metadata from module.json
    id=$(jq -r '.id' "$module_dir/module.json")
    title=$(jq -r '.title' "$module_dir/module.json")
    description=$(jq -r '.description' "$module_dir/module.json")
    version=$(jq -r '.version' "$module_dir/module.json")
    icon=$(jq -r '.icon' "$module_dir/module.json")
    author=$(jq -r '.author // empty' "$module_dir/module.json")

    # Count questions and categories
    question_count=$(jq '. | length' "$module_dir/questions.json")
    category_count=$(jq '.categories | length' "$module_dir/module.json")

    # Extract supported modes
    supported_modes=$(jq -c '.config.supportedModes' "$module_dir/module.json")

    # Create zip archive (flat structure, no containing directory)
    zip_name="$module_name.quizme.zip"
    zip_path="$DIST_DIR/modules/$zip_name"
    (cd "$module_dir" && zip -q "$zip_path" module.json questions.json knowledge.json)

    # Get zip file size in bytes
    if [[ "$(uname)" == "Darwin" ]]; then
        zip_size=$(stat -f%z "$zip_path")
    else
        zip_size=$(stat -c%s "$zip_path")
    fi

    download_url="$BASE_URL/modules/$zip_name"

    echo "  id:             $id"
    echo "  version:        $version"
    echo "  questions:      $question_count"
    echo "  categories:     $category_count"
    echo "  zip size:       $zip_size bytes"
    echo "  download URL:   $download_url"

    # Build the module entry JSON
    entry=$(jq -n \
        --arg id "$id" \
        --arg title "$title" \
        --arg description "$description" \
        --arg version "$version" \
        --arg icon "$icon" \
        --arg author "$author" \
        --argjson questionCount "$question_count" \
        --argjson categoryCount "$category_count" \
        --argjson supportedModes "$supported_modes" \
        --arg downloadURL "$download_url" \
        --argjson size "$zip_size" \
        '{
            id: $id,
            title: $title,
            description: $description,
            version: $version,
            icon: $icon,
            author: (if $author == "" then null else $author end),
            questionCount: $questionCount,
            categoryCount: $categoryCount,
            supportedModes: $supportedModes,
            downloadURL: $downloadURL,
            size: $size
        }')

    MODULE_ENTRIES=$(echo "$MODULE_ENTRIES" | jq --argjson entry "$entry" '. + [$entry]')
    MODULE_COUNT=$((MODULE_COUNT + 1))
done

if [ "$MODULE_COUNT" -eq 0 ]; then
    echo "Warning: No modules found in $MODULES_DIR" >&2
fi

# Write index.json
jq -n --argjson modules "$MODULE_ENTRIES" '{
    version: "1",
    modules: $modules
}' > "$DIST_DIR/index.json"

echo ""
echo "Build complete: $MODULE_COUNT module(s) packaged"
echo "  Index:   $DIST_DIR/index.json"
echo "  Modules: $DIST_DIR/modules/"
