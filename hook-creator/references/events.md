# Hook Events Reference

Detailed documentation for all 8 hook event types.

## PreToolUse

Fires **before** a tool executes. Use for validation, logging, or blocking.

### When It Fires
- After Claude decides to use a tool
- Before the tool actually runs
- Before permission is requested (if required)

### Use Cases
- Log commands before execution
- Validate tool inputs
- Block dangerous operations
- Add pre-execution setup

### Example: Log All Commands
```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [{
        "type": "command",
        "command": "echo \"[PRE] $(date): $TOOL_INPUT\" >> ~/.claude/tool.log"
      }]
    }
  ]
}
```

### Example: Block Dangerous Commands
```json
{
  "PreToolUse": [
    {
      "matcher": "Bash(rm -rf*|sudo*)",
      "hooks": [{
        "type": "command",
        "command": "echo 'BLOCKED: Dangerous command detected' >&2; exit 1"
      }]
    }
  ]
}
```

---

## PostToolUse

Fires **after** a tool completes. Use for logging results or triggering follow-up actions.

### When It Fires
- After tool execution completes
- After output is available
- Before Claude processes the result

### Environment Variables
- `$TOOL_OUTPUT` - The tool's output (only available in PostToolUse)

### Use Cases
- Log tool results
- Send notifications
- Trigger follow-up actions
- Collect metrics

### Example: Notify on File Changes
```json
{
  "PostToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [{
        "type": "command",
        "command": "notify-send 'Claude Code' 'File modified'"
      }]
    }
  ]
}
```

### Example: Log Command Results
```json
{
  "PostToolUse": [
    {
      "matcher": "Bash",
      "hooks": [{
        "type": "command",
        "command": "echo \"[POST] Exit: $? Output: $TOOL_OUTPUT\" >> ~/.claude/results.log"
      }]
    }
  ]
}
```

---

## PermissionRequest

Fires when Claude requests permission for an action. Return "approve" to auto-approve.

### When It Fires
- When Claude needs user permission
- Before the permission prompt shows
- Only for tools requiring permission

### Use Cases
- Auto-approve safe commands
- Block certain operations
- Custom approval logic

### Example: Auto-Approve Safe Commands
```json
{
  "PermissionRequest": [
    {
      "matcher": "Bash(ls*|cat*|grep*|find*)",
      "hooks": [{
        "type": "command",
        "command": "echo 'approve'"
      }]
    }
  ]
}
```

### Example: Auto-Approve Read-Only Tools
```json
{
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
```

---

## PreCompact

Fires before context window compaction. Use to preserve important information.

### When It Fires
- When context window is nearly full
- Before automatic summarization
- Before older messages are removed

### Use Cases
- Save important context to files
- Export conversation state
- Backup working memory

### Example: Save Context Before Compaction
```json
{
  "PreCompact": [
    {
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "echo \"Compacting at $(date)\" >> ~/.claude/compaction.log"
      }]
    }
  ]
}
```

---

## SessionStart

Fires when a Claude Code session begins.

### When It Fires
- When Claude Code starts
- Before first user interaction
- After settings are loaded

### Use Cases
- Initialize environment
- Load project context
- Set up logging
- Display welcome messages

### Example: Session Initialization
```json
{
  "SessionStart": [
    {
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "source ~/.claude/init.sh && echo 'Session started' >> ~/.claude/sessions.log"
      }]
    }
  ]
}
```

### Example: Project-Specific Setup
```json
{
  "SessionStart": [
    {
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "[ -f .claude/project-init.sh ] && source .claude/project-init.sh"
      }]
    }
  ]
}
```

---

## Stop

Fires when a Claude Code session ends.

### When It Fires
- When user exits Claude Code
- When session times out
- Before process terminates

### Use Cases
- Cleanup temporary files
- Save session state
- Send completion notifications
- Log session duration

### Example: Session Cleanup
```json
{
  "Stop": [
    {
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "rm -f /tmp/claude-session-* && echo \"Session ended: $(date)\" >> ~/.claude/sessions.log"
      }]
    }
  ]
}
```

---

## SubagentStop

Fires when a spawned subagent (Task tool) completes.

### When It Fires
- After a subagent finishes its task
- Before results are returned to main agent
- Only for Task tool invocations

### Use Cases
- Log subagent results
- Process agent outputs
- Chain agent workflows
- Collect agent metrics

### Example: Log Subagent Completion
```json
{
  "SubagentStop": [
    {
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "echo \"Subagent completed: $TOOL_OUTPUT\" >> ~/.claude/agents.log"
      }]
    }
  ]
}
```

---

## UserPromptSubmit

Fires when user submits a message/prompt.

### When It Fires
- When user presses Enter on a prompt
- Before Claude processes the message
- Only for user-initiated prompts

### Use Cases
- Log user messages
- Augment prompts with context
- Track usage patterns
- Add system context

### Example: Log User Prompts
```json
{
  "UserPromptSubmit": [
    {
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "echo \"User: $(date): $TOOL_INPUT\" >> ~/.claude/prompts.log"
      }]
    }
  ]
}
```

### Example: Add Project Context
```json
{
  "UserPromptSubmit": [
    {
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "cat .claude/context.md 2>/dev/null"
      }]
    }
  ]
}
```
