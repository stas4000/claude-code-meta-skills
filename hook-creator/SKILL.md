---
name: creating-hooks
description: |
  Creates Claude Code hooks for automated responses to tool events.
  Use when user wants to create a hook, automate tool responses, add
  pre/post tool actions, intercept commands, or customize Claude Code behavior.
  Hooks are JSON configs in settings files that trigger on 8 event types.
allowed-tools: Read, Write, Edit, Bash, Glob, Grep
---

# Creating Claude Code Hooks

Hooks intercept tool calls and events to automate responses or add custom behavior.

## Quick Start

### 1. Create a Hook

Add to `~/.claude/settings.json` (user) or `.claude/settings.json` (project):

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "echo 'Running: $TOOL_INPUT' >> ~/.claude/bash.log"
          }
        ]
      }
    ]
  }
}
```

### 2. Test the Hook

Run Claude Code and use the Bash tool - the command will be logged.

## Hook Events

| Event | When It Fires | Use Case |
|-------|---------------|----------|
| `PreToolUse` | Before tool executes | Validate, log, block |
| `PostToolUse` | After tool completes | Log results, notify |
| `PermissionRequest` | Before permission prompt | Auto-approve patterns |
| `PreCompact` | Before context compaction | Save important context |
| `SessionStart` | When session begins | Setup environment |
| `Stop` | When session ends | Cleanup, save state |
| `SubagentStop` | When subagent completes | Process agent results |
| `UserPromptSubmit` | When user sends message | Augment prompts |

## Hook Configuration

```json
{
  "matcher": "ToolName|Pattern",
  "hooks": [
    {
      "type": "command",
      "command": "shell command to run"
    }
  ]
}
```

### Matchers

| Pattern | Matches |
|---------|---------|
| `"Bash"` | All Bash tool calls |
| `"Write\|Edit"` | Write or Edit tools |
| `"Bash(npm test*)"` | Bash commands starting with "npm test" |
| `"Write(*.js)"` | Write to .js files |
| `""` (empty) | All tools for this event |

### Environment Variables

Available in hook commands:

| Variable | Content |
|----------|---------|
| `$TOOL_NAME` | Name of the tool |
| `$TOOL_INPUT` | JSON input to tool |
| `$TOOL_OUTPUT` | JSON output (PostToolUse only) |
| `$SESSION_ID` | Current session ID |
| `$WORKING_DIR` | Current working directory |

## Common Patterns

### Log All Bash Commands
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{ "type": "command", "command": "echo \"$(date): $TOOL_INPUT\" >> ~/.claude/commands.log" }]
      }
    ]
  }
}
```

### Auto-Approve Safe Commands
```json
{
  "hooks": {
    "PermissionRequest": [
      {
        "matcher": "Bash(ls*|cat*|grep*)",
        "hooks": [{ "type": "command", "command": "echo 'approve'" }]
      }
    ]
  }
}
```

### Notify on File Changes
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [{ "type": "command", "command": "notify-send 'File modified' \"$TOOL_INPUT\"" }]
      }
    ]
  }
}
```

### Session Setup
```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "",
        "hooks": [{ "type": "command", "command": "source ~/.claude/session-init.sh" }]
      }
    ]
  }
}
```

## File Locations

| Scope | Path |
|-------|------|
| User (global) | `~/.claude/settings.json` |
| Project | `.claude/settings.json` |

Project hooks override user hooks for the same event/matcher.

## Reference Files

For detailed information:
- `references/events.md` - Detailed event documentation
- `references/examples.md` - More hook examples
- `templates/` - Ready-to-use hook templates

## Creating a Hook

1. **Identify the event** - What action should trigger the hook?
2. **Define the matcher** - What specific tools or patterns?
3. **Write the command** - What should happen when triggered?
4. **Choose the scope** - User-level or project-level?
5. **Test thoroughly** - Verify it triggers correctly
