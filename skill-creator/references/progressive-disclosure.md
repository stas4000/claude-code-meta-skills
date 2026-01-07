# Progressive Disclosure Patterns

Progressive disclosure is the most important concept for building effective skills. It means showing just enough information to help Claude decide what to do next, then revealing more details as needed.

## Why It Matters

Skills share Claude's context window with:
- Conversation history
- Other skills' metadata
- The user's request
- Tool outputs

Loading everything at once wastes tokens and dilutes focus.

## The Pattern

```
Level 1: SKILL.md frontmatter
├── name + description (always loaded for discovery)
│
Level 2: SKILL.md body
├── Overview + navigation (loaded when skill triggers)
│
Level 3: Reference files
├── references/domain-a.md (loaded on demand)
├── references/domain-b.md (loaded on demand)
│
Level 4: Scripts
└── scripts/main.py (executed, output only)
```

## Token Cost by Level

| Level | When Loaded | Token Cost |
|-------|-------------|------------|
| Frontmatter | Always (startup) | ~50-100 |
| SKILL.md body | When skill triggers | ~200-500 |
| Reference files | On demand | ~100-1000 each |
| Script output | After execution | Varies |

## Implementation Patterns

### Pattern 1: Domain-Based Organization

```markdown
# SKILL.md

## Available Domains

- **Finance**: Revenue, billing → [references/finance.md](references/finance.md)
- **Sales**: Pipeline, deals → [references/sales.md](references/sales.md)
- **Product**: Usage metrics → [references/product.md](references/product.md)

## Quick Search

```bash
grep -i "keyword" references/*.md
```
```

Claude reads only the relevant domain file.

### Pattern 2: Complexity Layering

```markdown
# SKILL.md

## Basic Usage

[Simple instructions here - most users need only this]

## Advanced Features

For advanced usage, see [references/advanced.md](references/advanced.md)

## API Reference

For complete API details, see [references/api.md](references/api.md)
```

Claude loads advanced content only when needed.

### Pattern 3: Conditional Details

```markdown
# SKILL.md

## Creating Documents

Use docx-js library. See [references/creating.md](references/creating.md)

## Editing Documents

For simple edits, modify XML directly.

**For tracked changes**: See [references/redlining.md](references/redlining.md)
**For OOXML details**: See [references/ooxml.md](references/ooxml.md)
```

## Anti-Patterns

### Deeply Nested References

**Bad**:
```
SKILL.md → advanced.md → details.md → specifics.md
```

Claude may only partially read deeply nested files.

**Good**:
```
SKILL.md → [all reference files at same level]
```

Keep references one level deep from SKILL.md.

### Duplicating Content

**Bad**: Same information in SKILL.md AND reference files

**Good**: Information lives in ONE place only

### Embedding Everything

**Bad**: 2000-line SKILL.md with all documentation inline

**Good**: 200-line SKILL.md with links to reference files

## Table of Contents for Long Files

For reference files over 100 lines, add a TOC:

```markdown
# API Reference

## Contents
- Authentication
- Core Methods
- Advanced Features
- Error Handling
- Examples

## Authentication
...

## Core Methods
...
```

This helps Claude see the full scope even with partial reads.
