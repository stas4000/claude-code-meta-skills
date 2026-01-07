# Reference Skill Template (Progressive Disclosure)

Use this template for skills with multiple domains or extensive documentation.

---

## Directory Structure

```
skill-name/
├── SKILL.md
└── references/
    ├── domain-a.md
    ├── domain-b.md
    ├── domain-c.md
    └── examples.md
```

---

## SKILL.md

```yaml
---
name: [skill-name-gerund-form]
description: |
  [Comprehensive description of all capabilities].
  Use when [list all trigger scenarios].
allowed-tools: Read, Write, Bash, Glob, Grep
---

# [Skill Title]

[Brief overview - what this skill provides access to.]

## Quick Start

[Most common action - immediate value]

## Available Domains

| Domain | Description | Reference |
|--------|-------------|-----------|
| [Domain A] | [What it covers] | [references/domain-a.md](references/domain-a.md) |
| [Domain B] | [What it covers] | [references/domain-b.md](references/domain-b.md) |
| [Domain C] | [What it covers] | [references/domain-c.md](references/domain-c.md) |

## Decision Tree

```
Need [X]? → Read [references/domain-a.md]
Need [Y]? → Read [references/domain-b.md]
Need [Z]? → Read [references/domain-c.md]
Not sure? → Start with Quick Start above
```

## Quick Search

Find specific information:

```bash
grep -i "[keyword]" references/*.md
```

## Common Patterns

### Pattern 1: [Name]

[Brief description and example]

### Pattern 2: [Name]

[Brief description and example]

## Examples

See [references/examples.md](references/examples.md) for comprehensive examples.
```

---

## references/domain-a.md

```markdown
# [Domain A] Reference

## Overview

[Detailed explanation of this domain]

## Schema/Structure

[Tables, fields, API endpoints, etc.]

## Common Queries/Operations

### [Operation 1]

```[language]
[code example]
```

### [Operation 2]

```[language]
[code example]
```

## Best Practices

- [Practice 1]
- [Practice 2]
- [Practice 3]

## Gotchas

- [Warning 1]
- [Warning 2]
```

---

## references/examples.md

```markdown
# Examples

## Basic Examples

### Example 1: [Title]

**Goal**: [What we're trying to achieve]

**Code**:
```[language]
[complete working example]
```

**Output**:
```
[expected output]
```

### Example 2: [Title]

[Same structure]

## Advanced Examples

### Example 3: [Title]

[More complex example with explanation]

## Real-World Scenarios

### Scenario: [Business Case]

[Step-by-step walkthrough of a realistic use case]
```
