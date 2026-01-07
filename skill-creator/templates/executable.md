# Executable Skill Template (With Scripts)

Use this template for skills that include Python/Bash utility scripts.

---

## Directory Structure

```
skill-name/
├── SKILL.md
├── scripts/
│   ├── main.py           # Primary functionality
│   ├── validate.py       # Validation/verification
│   └── utils.py          # Shared utilities
└── references/
    ├── api.md            # API documentation
    └── troubleshooting.md
```

---

## SKILL.md

```yaml
---
name: [skill-name-gerund-form]
description: |
  [What this skill does with scripts].
  Use when [triggers that indicate script usage needed].
allowed-tools: Read, Write, Bash
---

# [Skill Title]

[Overview - what the scripts enable]

## Dependencies

Install required packages:

```bash
pip install [package1] [package2]
```

## Quick Start

```bash
python scripts/main.py [args]
```

## Available Scripts

| Script | Purpose | Usage |
|--------|---------|-------|
| `main.py` | [Primary action] | `python scripts/main.py [args]` |
| `validate.py` | [Validation] | `python scripts/validate.py [file]` |

## Workflow

### Step 1: [First Action]

```bash
python scripts/main.py input.txt
```

Output: [description of output]

### Step 2: [Validation]

```bash
python scripts/validate.py output.json
```

If validation fails, fix issues and retry Step 1.

### Step 3: [Final Action]

```bash
python scripts/main.py --finalize output.json
```

## Script Details

### main.py

**Purpose**: [Detailed purpose]

**Arguments**:
| Arg | Required | Description |
|-----|----------|-------------|
| `input` | Yes | [Description] |
| `--output` | No | [Description] |
| `--verbose` | No | Enable detailed logging |

**Example**:
```bash
python scripts/main.py data.csv --output result.json --verbose
```

### validate.py

**Purpose**: Verify output before proceeding

**Returns**: "OK" on success, or list of errors

## Error Handling

Scripts handle errors explicitly:

| Error | Meaning | Solution |
|-------|---------|----------|
| `FileNotFoundError` | Input missing | Check file path |
| `ValidationError` | Invalid format | See error message |
| `APIError` | External failure | Retry or check credentials |

## API Reference

See [references/api.md](references/api.md) for complete API documentation.

## Troubleshooting

See [references/troubleshooting.md](references/troubleshooting.md) for common issues.
```

---

## scripts/main.py Template

```python
#!/usr/bin/env python3
"""
[Script description]

Usage:
    python main.py <input> [--output OUTPUT] [--verbose]

Example:
    python main.py data.csv --output result.json
"""

import argparse
import json
import sys
from pathlib import Path


def main(input_path: str, output_path: str = None, verbose: bool = False) -> dict:
    """
    Main processing function.

    Args:
        input_path: Path to input file
        output_path: Optional output path (default: stdout)
        verbose: Enable detailed logging

    Returns:
        dict: Processing results
    """
    input_file = Path(input_path)

    # Validate input exists
    if not input_file.exists():
        print(f"Error: Input file not found: {input_path}", file=sys.stderr)
        sys.exit(1)

    if verbose:
        print(f"Processing: {input_path}")

    # Process the file
    try:
        result = process_file(input_file)
    except Exception as e:
        print(f"Error processing file: {e}", file=sys.stderr)
        sys.exit(1)

    # Output results
    if output_path:
        output_file = Path(output_path)
        output_file.write_text(json.dumps(result, indent=2))
        if verbose:
            print(f"Output written to: {output_path}")
    else:
        print(json.dumps(result, indent=2))

    return result


def process_file(path: Path) -> dict:
    """Process the input file and return results."""
    # Implementation here
    content = path.read_text()
    return {"status": "success", "lines": len(content.splitlines())}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", help="Input file path")
    parser.add_argument("--output", "-o", help="Output file path")
    parser.add_argument("--verbose", "-v", action="store_true", help="Verbose output")

    args = parser.parse_args()
    main(args.input, args.output, args.verbose)
```

---

## scripts/validate.py Template

```python
#!/usr/bin/env python3
"""
Validate output before proceeding.

Usage:
    python validate.py <file>

Returns:
    "OK" if valid, or prints errors and exits with code 1.
"""

import json
import sys
from pathlib import Path


def validate(file_path: str) -> list:
    """
    Validate the file and return list of errors.

    Args:
        file_path: Path to file to validate

    Returns:
        list: Empty if valid, otherwise list of error messages
    """
    errors = []
    path = Path(file_path)

    if not path.exists():
        return [f"File not found: {file_path}"]

    try:
        data = json.loads(path.read_text())
    except json.JSONDecodeError as e:
        return [f"Invalid JSON: {e}"]

    # Add validation rules here
    if "status" not in data:
        errors.append("Missing required field: status")

    if data.get("status") == "error":
        errors.append(f"Processing failed: {data.get('message', 'unknown error')}")

    return errors


def main():
    if len(sys.argv) != 2:
        print("Usage: python validate.py <file>", file=sys.stderr)
        sys.exit(1)

    errors = validate(sys.argv[1])

    if errors:
        print("Validation failed:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        sys.exit(1)

    print("OK")


if __name__ == "__main__":
    main()
```
