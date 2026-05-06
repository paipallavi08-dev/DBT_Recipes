#!/bin/bash

# --- Configuration ---

# The input string containing newline-separated YAML file paths.
INPUT_FILES_STRING=$(find . -type f -name '*sources.yml')

# Tables with this suffix are excluded
VAR_AUTH_SUFFIX="{{ var('adverity_auth', false) }}"

# Name of the single output JSON file
OUTPUT_FILENAME="table_to_platform_mappings.json"

# --- Script Body ---

# Check for yq dependency
if ! command -v yq &> /dev/null; then
    echo "Error: yq command not found. Please install yq." >&2
    exit 1
fi

# Check for jq dependency
if ! command -v jq &> /dev/null; then
    echo "Error: jq command not found. Please install jq." >&2
    exit 1
fi

mapfile -t filepaths <<< "$INPUT_FILES_STRING"

# Array to store individual mapping objects like {"table_name": "platform_name"}
declare -a all_table_to_platform_mappings=()

for filepath in "${filepaths[@]}"; do
    if [ -z "$filepath" ]; then
        continue
    fi

    echo "Processing file: '$filepath'"

    platform_dir_name=$(echo "$filepath" | awk -F'/' '{print $3}')
    if [[ -z "$platform_dir_name" || ! "$platform_dir_name" == platform_* ]]; then
        echo "Warning: Could not determine platform directory for '$filepath'. Skipping." >&2
        continue
    fi
    platform_name="${platform_dir_name#platform_}"

    if [ -z "$platform_name" ]; then
        echo "Warning: Extracted platform name is empty for '$filepath' (from '$platform_dir_name'). Skipping." >&2
        continue
    fi

    if [ ! -f "$filepath" ]; then
        echo "Warning: Source file '$filepath' not found. Skipping." >&2
        continue
    fi

    # Process table names:
    # 1. yq extracts raw names.
    # 2. jq -R processes each raw name:
    #    a. If raw name ends with VAR_AUTH_SUFFIX (passed as $exclusion_suffix), it's excluded (jq 'empty').
    #    b. Otherwise (not excluded), trailing '*' is removed using sub("\\*$"; "").
    # 3. jq -s 'unique': Collects all processed and included names for this platform into a unique JSON array.
    table_names_json=$( \
        yq -r '.sources[0].tables[].name' "$filepath" 2>/dev/null | \
        jq -R --arg exclusion_suffix "$VAR_AUTH_SUFFIX" '
            if (endswith($exclusion_suffix)) then
              empty
            else
              sub("\\*$"; "")
            end
        ' | \
        jq -s 'unique' \
    )

    if [ "$table_names_json" == "[]" ]; then
        echo "Warning: No table names for '$platform_name' after exclusion/transformation (or none found initially)." >&2
    else
        echo "Collected transformed table names for '$platform_name'."
    fi

    # For the current platform, iterate over its unique transformed table names (in table_names_json)
    # and create individual {"table_name": "platform_name"} mapping objects.
    mapfile -t current_platform_mapping_objects < <(echo "$table_names_json" | jq -c --arg pn "$platform_name" '.[] | {(.): $pn}')
    
    for mapping_obj_str in "${current_platform_mapping_objects[@]}"; do
        # mapfile with -t might leave an empty element if jq outputs nothing and then a newline,
        # though jq -c .[] on an empty array "[]" should produce no output.
        # This check is a safeguard.
        if [ -n "$mapping_obj_str" ]; then 
             all_table_to_platform_mappings+=("$mapping_obj_str")
        fi
    done
    echo "---"
done

temp_json_output=""
if [ ${#all_table_to_platform_mappings[@]} -gt 0 ]; then
    # Each element in all_table_to_platform_mappings is a string like {"tableX": "platformY"}
    # jq -s 'add' merges these. If a table name key is repeated, the last one processed "wins".
    temp_json_output=$(printf "%s\n" "${all_table_to_platform_mappings[@]}" | jq -s 'add')
else
    temp_json_output="{}"
fi

echo "$temp_json_output" | jq . > "$OUTPUT_FILENAME"

echo "$0 script finished. Map of table names to platform names written to '$OUTPUT_FILENAME'"

# Important Notes:
#   - Tables ending with '$VAR_AUTH_SUFFIX' were excluded.
#   - For other tables, trailing '*' was removed.
#   - If a transformed table name exists in multiple platforms, the platform listed will be the last one processed containing that table.
