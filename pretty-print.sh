#!/bin/bash

# ==============================================================================
# Script Name: format_all_json.sh
# Description: This script finds all files with the .json extension in the
#              current directory and formats them in-place using jq. It handles
#              errors on a per-file basis.
# ==============================================================================

# --- Pre-flight Check ---
# Check if jq is installed and available in the system's PATH.
if ! command -v jq &> /dev/null
then
    echo "Error: 'jq' command not found."
    echo "Please install jq (see https://jqlang.github.io/jq/download/) and ensure it is in your PATH."
    exit 1
fi

# --- Main Logic ---
echo "Starting to format all .json files in the current directory..."

# Initialize counters for the summary report.
success_count=0
error_count=0
shopt -s nullglob # Ensures the loop doesn't run if no files match *.json

file_list=(*.json)

if [ ${#file_list[@]} -eq 0 ]; then
    echo "No .json files found to process."
    exit 0
fi


for json_file in "${file_list[@]}"
do
    echo "-> Processing '$json_file'..."

    # Define a temporary file name.
    tmp_file="${json_file}.tmp"

    # Attempt to format the file using jq.
    # The 'if' statement checks the exit code of jq to determine success.
    if jq '.' "$json_file" > "$tmp_file"
    then
        # If jq was successful, replace the original file with the temp file.
        mv "$tmp_file" "$json_file"
        echo "   ...Success"
        success_count=$((success_count + 1))
    else
        # If jq failed, print an error and remove the (likely empty) temp file.
        echo "   ...ERROR: Failed to process. The file might contain invalid JSON. Skipping."
        rm -f "$tmp_file"
        error_count=$((error_count + 1))
    fi
done

# --- Completion Summary ---
echo "----------------------------------------"
echo "Formatting complete."
echo "Summary: $success_count file(s) formatted successfully, $error_count file(s) failed."
