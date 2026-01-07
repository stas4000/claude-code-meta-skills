# Available Agent Tools

Complete reference for tools that can be assigned to agents.

## File System Tools

### Read
Read file contents.
```
Purpose: View file contents
Example use: Analyzing code, reading configs
```

### Write
Create or overwrite files.
```
Purpose: Create new files
Example use: Generating code, creating configs
```

### Edit
Modify existing files.
```
Purpose: Make targeted changes to files
Example use: Fixing bugs, updating code
```

### Glob
Find files by pattern.
```
Purpose: Search for files matching patterns
Example use: Finding all *.ts files, locating configs
Patterns: "**/*.js", "src/**/*.tsx", "*.md"
```

### Grep
Search file contents.
```
Purpose: Find text patterns in files
Example use: Finding function definitions, searching for imports
```

### LS
List directory contents.
```
Purpose: See what's in a directory
Example use: Exploring project structure
```

## Execution Tools

### Bash
Run shell commands.
```
Purpose: Execute terminal commands
Example use: Running tests, building projects, git operations
Caution: Powerful - use carefully
```

### Task
Spawn sub-agents.
```
Purpose: Delegate to specialized agents
Example use: Complex multi-step workflows
```

## Web Tools

### WebFetch
Fetch URL contents.
```
Purpose: Retrieve web page content
Example use: Reading documentation, fetching API specs
```

### WebSearch
Search the web.
```
Purpose: Find information online
Example use: Researching libraries, finding examples
```

## Notebook Tools

### NotebookRead
Read Jupyter notebooks.
```
Purpose: View notebook contents
Example use: Analyzing data science code
```

### NotebookEdit
Modify Jupyter notebooks.
```
Purpose: Edit notebook cells
Example use: Updating analysis code
```

## Tool Combinations by Role

### Code Reviewer
```yaml
tools: Read, Grep, Glob
```
Needs to read and search code, but not modify.

### Researcher
```yaml
tools: Read, Grep, Glob, WebFetch, WebSearch
```
Needs to search codebase and web for information.

### Test Writer
```yaml
tools: Read, Write, Edit, Bash, Glob, Grep
```
Needs full file access plus running tests.

### Documentation Writer
```yaml
tools: Read, Write, Edit, Glob, Grep, WebFetch, WebSearch
```
Needs to read code, write docs, and research.

### Refactoring Agent
```yaml
tools: Read, Write, Edit, Bash, Glob, Grep
```
Needs full file access and ability to run verification.

### Security Auditor
```yaml
tools: Read, Grep, Glob, Bash
```
Needs to read code, search patterns, run security scanners.

### Full Automation
```yaml
tools: *
```
Access to all tools - use sparingly.

## Tool Selection Guidelines

### Start Minimal
Begin with the fewest tools needed, add more if required.

### Read-Only First
If the agent only analyzes, don't give write access.

### Consider Security
Bash and Write tools can modify the system - use when necessary.

### Match the Task
| Task | Essential Tools |
|------|-----------------|
| Analysis | Read, Grep, Glob |
| Research | +WebFetch, WebSearch |
| Code changes | +Write, Edit |
| Build/test | +Bash |
| Everything | * |

## Special Tool: Asterisk (*)

```yaml
tools: *
```

Grants access to ALL available tools. Use when:
- Agent needs maximum flexibility
- Task requirements are unpredictable
- You trust the agent's judgment

Avoid when:
- Read-only analysis is sufficient
- Security is a concern
- Agent has narrow scope
