# Claude Code Meta Skills

**Self-extending capabilities for Claude Code** - Skills that create skills, hooks, and agents.

These "meta skills" enable Claude Code to extend its own capabilities by creating new skills, hooks, and custom agents. They are the foundation for building an infinitely customizable AI coding assistant.

## What Are Meta Skills?

Meta skills are Claude Code skills that help you create MORE Claude Code extensions:

| Meta Skill | Creates | Purpose |
|------------|---------|---------|
| **skill-creator** | Skills | Build new capabilities with markdown |
| **hook-creator** | Hooks | Automate responses to Claude events |
| **agent-creator** | Agents | Spawn specialized AI sub-agents |

Together, they form a powerful self-improvement loop: **Claude can extend itself**.

---

## Quick Start

### Installation

Copy skills to your Claude Code skills directory:

```bash
# Clone the repository
git clone https://github.com/stas4000/claude-code-meta-skills.git

# Copy to user skills (available in all projects)
cp -r claude-code-meta-skills/skill-creator ~/.claude/skills/
cp -r claude-code-meta-skills/hook-creator ~/.claude/skills/
cp -r claude-code-meta-skills/agent-creator ~/.claude/skills/

# Or copy to project skills (available only in current project)
mkdir -p .claude/skills
cp -r claude-code-meta-skills/* .claude/skills/
```

### Usage

Once installed, simply ask Claude Code to create what you need:

```
"Create a skill that helps me work with Docker containers"
"Create a hook that logs all file changes"
"Create an agent that specializes in reviewing TypeScript code"
```

Claude will automatically use the appropriate meta skill.

---

## The Three Pillars

### 1. Skills - Custom Capabilities

Skills are markdown files that give Claude new abilities. They're the most powerful way to extend Claude Code.

**What skills can do:**
- Add domain knowledge (company data, APIs, workflows)
- Provide step-by-step procedures
- Include executable scripts
- Reference external documentation

**Example - Creating a Slack integration skill:**
```
You: "Create a skill for sending Slack messages"

Claude uses skill-creator to generate:
~/.claude/skills/sending-slack-messages/
├── SKILL.md           # Main instructions
├── references/
│   └── api.md         # Slack API details
└── scripts/
    └── send.py        # Python helper
```

**Skill Types:**
| Type | Complexity | Use Case |
|------|------------|----------|
| Simple | Low | Single-purpose, no scripts |
| Reference | Medium | Multiple domains, progressive disclosure |
| Executable | Medium-High | Includes Python/Bash scripts |
| Workflow | High | Multi-step processes with validation |

### 2. Hooks - Event Automation

Hooks intercept Claude Code events and run custom commands. They're defined in JSON and live in settings files.

**Hook Events:**
| Event | When It Fires | Common Use |
|-------|---------------|------------|
| `PreToolUse` | Before tool runs | Log, validate, block |
| `PostToolUse` | After tool completes | Log results, notify |
| `PermissionRequest` | Before permission prompt | Auto-approve safe commands |
| `SessionStart` | Session begins | Environment setup |
| `Stop` | Session ends | Cleanup, save state |
| `UserPromptSubmit` | User sends message | Augment prompts |
| `PreCompact` | Before context compaction | Save important context |
| `SubagentStop` | Subagent completes | Process agent results |

**Example - Auto-approve safe commands:**
```json
{
  "hooks": {
    "PermissionRequest": [
      {
        "matcher": "Bash(ls*|cat*|grep*)",
        "hooks": [{
          "type": "command",
          "command": "echo 'approve'"
        }]
      }
    ]
  }
}
```

**Hook Templates Included:**
- `auto-approve.json` - Approve safe read-only operations
- `logging.json` - Complete command and file logging
- `notifications.json` - Desktop notifications (Linux/macOS)
- `security.json` - Block dangerous operations

### 3. Agents - Specialized AI Workers

Agents are custom Claude Code sub-processes that can be spawned for specific tasks. They run in isolated contexts with defined tool permissions.

**What agents can do:**
- Specialize in specific domains (code review, testing, docs)
- Have restricted or expanded tool access
- Run complex multi-step workflows
- Be invoked automatically or manually

**Example - PR Reviewer Agent:**
```yaml
---
name: pr-reviewer
description: |
  Reviews pull requests for code quality, bugs, and best practices.
  Use when user asks to review a PR or audit commits.
tools: Read, Grep, Glob, Bash
---

# PR Reviewer Agent

## Workflow
1. Get changed files: `git diff --name-only origin/main`
2. Read each changed file
3. Analyze for issues
4. Provide structured feedback
```

**Invoke via:**
```
"Use the Task tool with subagent_type='pr-reviewer' to review the latest changes"
```

Or let Claude auto-delegate based on the agent's description.

---

## How Meta Skills Work

### The Self-Extension Loop

```
┌──────────────────────────────────────────────────┐
│                    USER                          │
│        "Create a skill for X"                    │
└────────────────────┬─────────────────────────────┘
                     │
                     ▼
┌──────────────────────────────────────────────────┐
│              META SKILL                          │
│     (skill-creator / hook-creator /              │
│           agent-creator)                         │
│                                                  │
│  • Understands best practices                    │
│  • Has templates ready                           │
│  • Knows proper structure                        │
└────────────────────┬─────────────────────────────┘
                     │
                     ▼
┌──────────────────────────────────────────────────┐
│           NEW EXTENSION CREATED                  │
│                                                  │
│   ~/.claude/skills/new-skill/                    │
│   ~/.claude/settings.json (hooks)               │
│   ~/.claude/agents/new-agent.md                 │
└──────────────────────────────────────────────────┘
                     │
                     ▼
┌──────────────────────────────────────────────────┐
│        CLAUDE CODE NOW HAS NEW ABILITY           │
│                                                  │
│   Can be used immediately in current session     │
│   Available for all future sessions              │
└──────────────────────────────────────────────────┘
```

### Progressive Disclosure

Meta skills use progressive disclosure to stay efficient:

```
Level 1: SKILL.md frontmatter
├── Always loaded for discovery (~50-100 tokens)
│
Level 2: SKILL.md body
├── Loaded when skill triggers (~200-500 tokens)
│
Level 3: Reference files
├── Loaded on demand (~100-1000 tokens each)
│
Level 4: Scripts
└── Executed (output only, not loaded)
```

This keeps context window efficient while providing deep knowledge when needed.

---

## Automation Patterns

### 1. Workflow Automation with Hooks

Create a complete development workflow:

```json
{
  "hooks": {
    "SessionStart": [{"matcher": "", "hooks": [{"type": "command", "command": "source .env"}]}],
    "PostToolUse": [
      {"matcher": "Write(*.ts)", "hooks": [{"type": "command", "command": "npx prettier --write \"$TOOL_INPUT\""}]},
      {"matcher": "Edit(*.ts)", "hooks": [{"type": "command", "command": "npx eslint --fix \"$TOOL_INPUT\""}]}
    ],
    "PermissionRequest": [
      {"matcher": "Bash(npm test*|npm run*)", "hooks": [{"type": "command", "command": "echo 'approve'"}]}
    ]
  }
}
```

### 2. Agent Orchestration

Create multiple specialized agents that work together:

```
.claude/agents/
├── code-analyzer.md      # Read-only analysis
├── code-fixer.md         # Applies fixes
├── test-generator.md     # Creates tests
└── doc-writer.md         # Writes documentation
```

Then orchestrate:
```
"Analyze the auth module, then have the fixer address issues,
generator create tests, and doc-writer update the README"
```

### 3. Skill Chains

Create skills that reference other skills:

```markdown
# Project Setup Skill

## Workflow
1. Use `initializing-git` skill for repo setup
2. Use `configuring-eslint` skill for linting
3. Use `setting-up-testing` skill for test framework
```

### 4. Dynamic Skill Generation

Use Claude to create task-specific skills on the fly:

```
"Create a temporary skill for migrating our database schema,
including rollback procedures and validation steps"
```

---

## Best Practices

### For Skills

1. **Keep SKILL.md under 500 lines** - Use references for details
2. **Be specific in descriptions** - Claude uses this to decide when to trigger
3. **Use gerund naming** - `processing-pdfs` not `pdf-helper`
4. **Handle errors in scripts** - Don't punt to Claude
5. **Test across models** - Haiku, Sonnet, Opus

### For Hooks

1. **Start simple** - One hook at a time
2. **Test thoroughly** - Hooks can break workflows
3. **Use project scope** - For project-specific hooks
4. **Block dangerous commands** - Security first
5. **Log liberally** - Debugging is easier with logs

### For Agents

1. **Single responsibility** - One agent, one job
2. **Minimal tools** - Only what's needed
3. **Clear output format** - Consistent results
4. **Descriptive triggers** - Help Claude know when to use it

---

## Directory Structure

```
claude-code-meta-skills/
├── README.md                           # This file
├── skill-creator/
│   ├── SKILL.md                        # Main skill definition
│   ├── templates/
│   │   ├── simple.md                   # Basic skill template
│   │   ├── reference.md                # Progressive disclosure template
│   │   ├── executable.md               # With scripts template
│   │   └── workflow.md                 # Multi-step template
│   └── references/
│       ├── progressive-disclosure.md   # Token efficiency patterns
│       ├── scripts.md                  # Script best practices
│       └── testing.md                  # Evaluation-driven development
├── hook-creator/
│   ├── SKILL.md                        # Main skill definition
│   ├── templates/
│   │   ├── auto-approve.json           # Safe command approval
│   │   ├── logging.json                # Command logging
│   │   ├── notifications.json          # Desktop notifications
│   │   └── security.json               # Dangerous command blocking
│   ├── references/
│   │   ├── events.md                   # All 8 hook events
│   │   └── examples.md                 # Ready-to-use examples
│   └── scripts/
│       └── install-hooks.sh            # Hook installer
└── agent-creator/
    ├── SKILL.md                        # Main skill definition
    └── references/
        ├── best-practices.md           # Agent design guidelines
        ├── templates.md                # Ready-to-use agent templates
        └── tools.md                    # Available tools reference
```

---

## File Locations

| Type | User (Global) | Project (Local) |
|------|---------------|-----------------|
| Skills | `~/.claude/skills/` | `.claude/skills/` |
| Hooks | `~/.claude/settings.json` | `.claude/settings.json` |
| Agents | `~/.claude/agents/` | `.claude/agents/` |

Project-level overrides user-level for same-named items.

---

## Examples

### Create a Database Query Skill

```
"Create a skill for querying our PostgreSQL database with
common queries for the users, orders, and products tables"
```

### Create a Notification Hook

```
"Create a hook that sends me a Slack notification whenever
Claude modifies a file in the src/ directory"
```

### Create a Security Auditor Agent

```
"Create an agent that audits code for OWASP Top 10
vulnerabilities and outputs findings in a structured format"
```

---

## Advanced: Prompting Tips

### Skill Prompting

Be specific about:
- **Trigger scenarios** - When should Claude use this?
- **Required tools** - What capabilities does it need?
- **Output format** - How should results look?
- **Reference needs** - What domain knowledge is required?

### Hook Prompting

Specify:
- **Event type** - PreToolUse, PostToolUse, etc.
- **Matcher pattern** - Which tools/commands to match
- **Action** - What should happen
- **Scope** - User or project level

### Agent Prompting

Define:
- **Role** - What the agent specializes in
- **Capabilities** - What it can and can't do
- **Process** - Step-by-step workflow
- **Output** - How to format results

---

## Contributing

1. Fork the repository
2. Create your feature branch
3. Add your improvements
4. Submit a pull request

---

## License

MIT License - Use freely, contribute back.

---

## Acknowledgments

Built following [Anthropic's official Claude Code skill guidelines](https://docs.anthropic.com/claude-code/skills).

---

**Transform Claude Code into YOUR coding assistant. Create skills that match YOUR workflow.**
