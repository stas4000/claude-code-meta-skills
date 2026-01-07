# Workflow Skill Template (Multi-Step with Validation)

Use this template for complex multi-step processes with validation loops.

---

## Directory Structure

```
skill-name/
├── SKILL.md
├── scripts/
│   ├── step1_analyze.py
│   ├── step2_process.py
│   ├── step3_validate.py
│   └── step4_finalize.py
├── references/
│   ├── workflow-details.md
│   └── troubleshooting.md
└── templates/
    └── output_template.md
```

---

## SKILL.md

```yaml
---
name: [skill-name-gerund-form]
description: |
  [Multi-step workflow description].
  Use when [triggers that indicate this workflow is needed].
allowed-tools: Read, Write, Bash
---

# [Workflow Title]

[Overview of the complete workflow and what it achieves]

## Dependencies

```bash
pip install [packages]
```

## Workflow Overview

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│  1. Analyze │ → │  2. Process │ → │  3. Validate │ → │  4. Finalize │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
                                            ↓
                                     [If fails, fix
                                      and retry]
```

## Quick Start

Copy this checklist and track progress:

```
Workflow Progress:
- [ ] Step 1: Analyze input
- [ ] Step 2: Process data
- [ ] Step 3: Validate output
- [ ] Step 4: Finalize result
```

---

## Step 1: Analyze

**Purpose**: [What this step accomplishes]

**Command**:
```bash
python scripts/step1_analyze.py [input]
```

**Output**: `analysis.json`

**Verify before continuing**:
```bash
cat analysis.json | head -20
```

---

## Step 2: Process

**Purpose**: [What this step accomplishes]

**Command**:
```bash
python scripts/step2_process.py analysis.json
```

**Output**: `processed.json`

---

## Step 3: Validate

**Purpose**: Verify output before finalizing

**Command**:
```bash
python scripts/step3_validate.py processed.json
```

**If validation passes**: Proceed to Step 4

**If validation fails**:
1. Read error message
2. Fix the issue in Step 2
3. Re-run validation
4. Only proceed when validation passes

---

## Step 4: Finalize

**Purpose**: [What this step accomplishes]

**Command**:
```bash
python scripts/step4_finalize.py processed.json --output final_result.json
```

**Output**: `final_result.json`

---

## Validation Loop Pattern

```
┌──────────────────────────────────────┐
│                                      │
│   ┌──────────┐    ┌──────────────┐  │
│   │ Process  │ → │   Validate   │  │
│   └──────────┘    └──────────────┘  │
│        ↑                │            │
│        │                ↓            │
│        │         [Pass/Fail?]        │
│        │                │            │
│        └── [Fail] ──────┘            │
│                                      │
│              [Pass] ────────────────→ Continue
└──────────────────────────────────────┘
```

**Critical**: Do NOT proceed to finalization if validation fails.

---

## Error Recovery

| Error in Step | Recovery Action |
|---------------|-----------------|
| Step 1 fails | Check input file format |
| Step 2 fails | Review analysis.json, fix and retry |
| Step 3 fails | Fix issues, re-run Step 2, then validate again |
| Step 4 fails | Check processed.json, may need to restart from Step 2 |

---

## Complete Example

### Input

```
example_input.csv
```

### Execution

```bash
# Step 1
python scripts/step1_analyze.py example_input.csv
# Output: analysis.json

# Step 2
python scripts/step2_process.py analysis.json
# Output: processed.json

# Step 3 - Validation loop
python scripts/step3_validate.py processed.json
# If fails: fix and retry Step 2
# If passes: continue

# Step 4
python scripts/step4_finalize.py processed.json --output result.json
# Output: result.json
```

### Expected Output

```json
{
  "status": "success",
  "items_processed": 100,
  "output_file": "result.json"
}
```

---

## Workflow Details

For detailed information about each step, see [references/workflow-details.md](references/workflow-details.md).

## Troubleshooting

For common issues and solutions, see [references/troubleshooting.md](references/troubleshooting.md).
```

---

## scripts/step3_validate.py Template

```python
#!/usr/bin/env python3
"""
Validation script with detailed error messages.

Usage:
    python step3_validate.py <file>

Returns:
    Exits 0 with "OK" if valid
    Exits 1 with specific errors if invalid
"""

import json
import sys
from pathlib import Path


def validate(file_path: str) -> list:
    """
    Perform comprehensive validation.

    Returns list of errors (empty if valid).
    """
    errors = []
    path = Path(file_path)

    # Check file exists
    if not path.exists():
        return [f"File not found: {file_path}"]

    # Parse JSON
    try:
        data = json.loads(path.read_text())
    except json.JSONDecodeError as e:
        return [f"Invalid JSON at line {e.lineno}: {e.msg}"]

    # Required fields
    required = ["status", "data", "metadata"]
    for field in required:
        if field not in data:
            errors.append(f"Missing required field: '{field}'")

    # Status check
    if data.get("status") == "error":
        errors.append(f"Processing error: {data.get('message', 'unknown')}")

    # Data validation
    if "data" in data:
        if not isinstance(data["data"], list):
            errors.append("Field 'data' must be an array")
        elif len(data["data"]) == 0:
            errors.append("Field 'data' is empty - no items processed")

    # Custom validation rules
    for i, item in enumerate(data.get("data", [])):
        if "id" not in item:
            errors.append(f"Item {i}: missing 'id' field")
        if "value" in item and item["value"] < 0:
            errors.append(f"Item {i}: 'value' cannot be negative")

    return errors


def main():
    if len(sys.argv) != 2:
        print("Usage: python step3_validate.py <file>", file=sys.stderr)
        sys.exit(1)

    file_path = sys.argv[1]
    errors = validate(file_path)

    if errors:
        print(f"Validation FAILED for {file_path}:", file=sys.stderr)
        print("", file=sys.stderr)
        for i, error in enumerate(errors, 1):
            print(f"  {i}. {error}", file=sys.stderr)
        print("", file=sys.stderr)
        print("Fix these issues and re-run the previous step.", file=sys.stderr)
        sys.exit(1)

    print("OK - Validation passed")
    sys.exit(0)


if __name__ == "__main__":
    main()
```
