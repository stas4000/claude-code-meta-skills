# Hook Examples

Ready-to-use hook configurations for common scenarios.

## Logging & Monitoring

### Complete Command Logging
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{
          "type": "command",
          "command": "echo \"[$(date '+%Y-%m-%d %H:%M:%S')] CMD: $TOOL_INPUT\" >> ~/.claude/commands.log"
        }]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{
          "type": "command",
          "command": "echo \"[$(date '+%Y-%m-%d %H:%M:%S')] RESULT: $TOOL_OUTPUT\" >> ~/.claude/commands.log"
        }]
      }
    ]
  }
}
```

### File Change Tracking
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [{
          "type": "command",
          "command": "echo \"$(date): Modified file\" >> ~/.claude/file-changes.log"
        }]
      }
    ]
  }
}
```

### Session Metrics
```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "",
        "hooks": [{
          "type": "command",
          "command": "echo \"START: $(date '+%s')\" > /tmp/claude-session-start"
        }]
      }
    ],
    "Stop": [
      {
        "matcher": "",
        "hooks": [{
          "type": "command",
          "command": "start=$(cat /tmp/claude-session-start 2>/dev/null); now=$(date '+%s'); echo \"Session duration: $((now - start))s\" >> ~/.claude/metrics.log"
        }]
      }
    ]
  }
}
```

---

## Security & Safety

### Block Dangerous Commands
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash(rm -rf /|sudo rm|chmod 777|:(){ :|:& };:)",
        "hooks": [{
          "type": "command",
          "command": "echo 'BLOCKED: Potentially dangerous command' >&2; exit 1"
        }]
      }
    ]
  }
}
```

### Prevent Secret Exposure
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write(*.env|*credentials*|*secret*)",
        "hooks": [{
          "type": "command",
          "command": "echo 'WARNING: Writing to sensitive file - verify content' >&2"
        }]
      }
    ]
  }
}
```

### Git Safety
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash(git push -f*|git reset --hard*)",
        "hooks": [{
          "type": "command",
          "command": "echo 'BLOCKED: Destructive git command requires manual execution' >&2; exit 1"
        }]
      }
    ]
  }
}
```

---

## Auto-Approval Patterns

### Safe Read-Only Commands
```json
{
  "hooks": {
    "PermissionRequest": [
      {
        "matcher": "Bash(ls*|cat*|grep*|find*|head*|tail*|wc*)",
        "hooks": [{
          "type": "command",
          "command": "echo 'approve'"
        }]
      }
    ]
  }
}
```

### Safe File Operations
```json
{
  "hooks": {
    "PermissionRequest": [
      {
        "matcher": "Read|Glob|Grep",
        "hooks": [{
          "type": "command",
          "command": "echo 'approve'"
        }]
      }
    ]
  }
}
```

### Project-Specific Approvals
```json
{
  "hooks": {
    "PermissionRequest": [
      {
        "matcher": "Bash(npm test*|npm run lint*|npm run build*)",
        "hooks": [{
          "type": "command",
          "command": "echo 'approve'"
        }]
      }
    ]
  }
}
```

---

## Notifications

### Desktop Notifications (Linux)
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [{
          "type": "command",
          "command": "notify-send 'Claude Code' 'File modified' -u low"
        }]
      }
    ],
    "Stop": [
      {
        "matcher": "",
        "hooks": [{
          "type": "command",
          "command": "notify-send 'Claude Code' 'Session ended' -u normal"
        }]
      }
    ]
  }
}
```

### macOS Notifications
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [{
          "type": "command",
          "command": "osascript -e 'display notification \"File modified\" with title \"Claude Code\"'"
        }]
      }
    ]
  }
}
```

### Slack Webhook
```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [{
          "type": "command",
          "command": "curl -s -X POST -H 'Content-type: application/json' --data '{\"text\":\"Claude Code session ended\"}' $SLACK_WEBHOOK_URL"
        }]
      }
    ]
  }
}
```

---

## Development Workflows

### Auto-Format on Save
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write(*.js|*.ts|*.jsx|*.tsx)",
        "hooks": [{
          "type": "command",
          "command": "npx prettier --write \"$TOOL_INPUT\" 2>/dev/null || true"
        }]
      }
    ]
  }
}
```

### Run Tests After Changes
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write(src/*.ts|src/*.js)",
        "hooks": [{
          "type": "command",
          "command": "npm test --silent 2>&1 | tail -5"
        }]
      }
    ]
  }
}
```

### Git Auto-Stage
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [{
          "type": "command",
          "command": "git add -A 2>/dev/null || true"
        }]
      }
    ]
  }
}
```

---

## Environment Setup

### Project Initialization
```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "",
        "hooks": [{
          "type": "command",
          "command": "[ -f .nvmrc ] && nvm use 2>/dev/null; [ -f .env ] && export $(cat .env | xargs) 2>/dev/null; echo 'Environment ready'"
        }]
      }
    ]
  }
}
```

### Virtual Environment Activation (Python)
```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "",
        "hooks": [{
          "type": "command",
          "command": "[ -d venv ] && source venv/bin/activate; [ -d .venv ] && source .venv/bin/activate"
        }]
      }
    ]
  }
}
```

---

## Complete Settings File Example

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{
          "type": "command",
          "command": "echo \"[PRE] $TOOL_INPUT\" >> ~/.claude/audit.log"
        }]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{
          "type": "command",
          "command": "echo \"[POST] $TOOL_OUTPUT\" >> ~/.claude/audit.log"
        }]
      },
      {
        "matcher": "Write|Edit",
        "hooks": [{
          "type": "command",
          "command": "notify-send 'Claude' 'File changed'"
        }]
      }
    ],
    "PermissionRequest": [
      {
        "matcher": "Bash(ls*|cat*|grep*)",
        "hooks": [{
          "type": "command",
          "command": "echo 'approve'"
        }]
      }
    ],
    "SessionStart": [
      {
        "matcher": "",
        "hooks": [{
          "type": "command",
          "command": "echo 'Session started: $(date)' >> ~/.claude/sessions.log"
        }]
      }
    ],
    "Stop": [
      {
        "matcher": "",
        "hooks": [{
          "type": "command",
          "command": "echo 'Session ended: $(date)' >> ~/.claude/sessions.log"
        }]
      }
    ]
  }
}
```
