#!/bin/bash
# Install hooks from a template to settings.json

TEMPLATE="$1"
SCOPE="${2:-user}"  # user or project

if [ -z "$TEMPLATE" ]; then
    echo "Usage: install-hooks.sh <template.json> [user|project]"
    echo ""
    echo "Templates available:"
    ls -1 "$(dirname "$0")/../templates/"*.json 2>/dev/null | xargs -I{} basename {}
    exit 1
fi

# Determine settings file location
if [ "$SCOPE" = "project" ]; then
    SETTINGS_FILE=".claude/settings.json"
    mkdir -p .claude
else
    SETTINGS_FILE="$HOME/.claude/settings.json"
    mkdir -p "$HOME/.claude"
fi

# Find template file
SCRIPT_DIR="$(dirname "$0")"
if [ -f "$TEMPLATE" ]; then
    TEMPLATE_FILE="$TEMPLATE"
elif [ -f "$SCRIPT_DIR/../templates/$TEMPLATE" ]; then
    TEMPLATE_FILE="$SCRIPT_DIR/../templates/$TEMPLATE"
elif [ -f "$SCRIPT_DIR/../templates/${TEMPLATE}.json" ]; then
    TEMPLATE_FILE="$SCRIPT_DIR/../templates/${TEMPLATE}.json"
else
    echo "Error: Template not found: $TEMPLATE"
    exit 1
fi

echo "Installing hooks from: $TEMPLATE_FILE"
echo "To: $SETTINGS_FILE"
echo ""

# Extract hooks from template (handles both direct hooks and nested os-specific)
HOOKS=$(jq -r '.hooks // .linux.hooks // .macos.hooks // empty' "$TEMPLATE_FILE" 2>/dev/null)

if [ -z "$HOOKS" ] || [ "$HOOKS" = "null" ]; then
    echo "Error: No hooks found in template"
    exit 1
fi

# Create or update settings file
if [ -f "$SETTINGS_FILE" ]; then
    # Merge with existing settings
    EXISTING=$(cat "$SETTINGS_FILE")
    echo "$EXISTING" | jq --argjson newhooks "$HOOKS" '.hooks = (.hooks // {}) * $newhooks' > "$SETTINGS_FILE.tmp"
    mv "$SETTINGS_FILE.tmp" "$SETTINGS_FILE"
    echo "Merged hooks with existing settings"
else
    # Create new settings file
    echo "{\"hooks\": $HOOKS}" | jq '.' > "$SETTINGS_FILE"
    echo "Created new settings file with hooks"
fi

echo ""
echo "Installed hooks:"
jq '.hooks | keys[]' "$SETTINGS_FILE" 2>/dev/null

echo ""
echo "Done! Restart Claude Code for hooks to take effect."
