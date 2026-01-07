# Agent Best Practices

Guidelines for creating effective, maintainable agents.

## Naming Conventions

### Agent Names
- Use lowercase with hyphens: `code-reviewer`, `test-writer`
- Be descriptive but concise
- Use gerund form for actions: `reviewing-code` vs `code-review`

### File Names
- Match agent name: `code-reviewer.md`
- Place in correct location based on scope

## Description Writing

### Trigger Phrases
Include multiple ways users might invoke the agent:

```yaml
description: |
  Reviews code for bugs, security issues, and best practices.
  Use when user asks to review code, check for issues, audit files,
  find bugs, analyze code quality, or security review.
```

### Be Specific
- List exact capabilities
- Mention file types handled
- Note any limitations

## Tool Selection

### Principle of Least Privilege
Only request tools the agent actually needs:

| Task Type | Tools Needed |
|-----------|-------------|
| Read-only analysis | Read, Grep, Glob |
| Research | Read, Grep, Glob, WebFetch, WebSearch |
| Code modification | Read, Write, Edit, Bash, Glob, Grep |
| Full access | * (use sparingly) |

### Common Tool Combinations

```yaml
# Code analysis (no writes)
tools: Read, Grep, Glob

# Research with web
tools: Read, Grep, Glob, WebFetch, WebSearch

# Code writer
tools: Read, Write, Edit, Bash, Glob, Grep

# Full automation
tools: *
```

## Prompt Structure

### Essential Sections

1. **Role**: What the agent is and does
2. **Capabilities**: What it can accomplish
3. **Process**: Step-by-step workflow
4. **Output Format**: How to present results

### Optional Sections

- **Guidelines**: Rules and constraints
- **Examples**: Sample inputs/outputs
- **Error Handling**: What to do when things fail

## Single Responsibility

Each agent should do ONE thing well:

**Good**: `code-reviewer` - Reviews code for issues
**Bad**: `code-helper` - Reviews, refactors, tests, and documents code

Split complex tasks into multiple specialized agents.

## Output Consistency

Define clear output formats:

```markdown
### [Severity] Issue Title
- **File**: path/file.ts:line
- **Issue**: What's wrong
- **Impact**: Why it matters
- **Fix**: How to resolve
```

This enables:
- Consistent user experience
- Easier parsing of results
- Predictable behavior

## Testing Agents

Before deploying, test with:

1. **Happy path**: Normal use case
2. **Edge cases**: Empty files, large codebases
3. **Error cases**: Missing files, invalid input

## Agent Scope

### Project-Level (`.claude/agents/`)
- Project-specific tasks
- Uses project conventions
- Access to project context

### User-Level (`~/.claude/agents/`)
- Reusable across projects
- General-purpose utilities
- Personal workflows

## Common Mistakes

### Too Many Tools
```yaml
# Bad - why does a reviewer need Write?
tools: Read, Write, Edit, Bash, Glob, Grep
```

### Vague Description
```yaml
# Bad - when would this trigger?
description: Helps with code stuff
```

### No Output Format
```yaml
# Bad - unpredictable output
## Role
Finds bugs in code.
# Missing: Output Format section
```

### Monolithic Agent
```yaml
# Bad - too many responsibilities
name: super-agent
description: Does everything
```
