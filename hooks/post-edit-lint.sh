#!/bin/bash
# Post-edit lint hook
# Automatically runs linter after file edits (if project has linter configured)

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.file_path // empty')

# Exit if no file path
if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

# Check if file is a code file that should be linted
if [[ "$FILE_PATH" == *.ts ]] || [[ "$FILE_PATH" == *.tsx ]] || [[ "$FILE_PATH" == *.js ]] || [[ "$FILE_PATH" == *.jsx ]]; then
  # Check if project has a linter configured
  if [[ -f "package.json" ]] && grep -q '"lint"' package.json; then
    echo "Running linter on $FILE_PATH..."
    npm run lint -- --fix "$FILE_PATH" 2>&1 || true
  fi
fi

exit 0
