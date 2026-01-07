# Script Best Practices

When your skill includes Python or Bash scripts, follow these guidelines for reliable execution.

## Core Principles

### 1. Solve, Don't Punt

Scripts should handle errors explicitly, not fail and expect Claude to figure it out.

**Good**:
```python
def process_file(path):
    try:
        with open(path) as f:
            return f.read()
    except FileNotFoundError:
        print(f"File {path} not found, creating default")
        with open(path, 'w') as f:
            f.write('')
        return ''
    except PermissionError:
        print(f"Cannot access {path}, using default")
        return ''
```

**Bad**:
```python
def process_file(path):
    return open(path).read()  # Just fails
```

### 2. Document All Constants

No magic numbers. Every constant needs justification.

**Good**:
```python
# HTTP requests typically complete within 30 seconds
# Longer timeout accounts for slow connections
REQUEST_TIMEOUT = 30

# Three retries balances reliability vs speed
# Most intermittent failures resolve by retry 2
MAX_RETRIES = 3
```

**Bad**:
```python
TIMEOUT = 47  # Why 47?
RETRIES = 5   # Why 5?
```

### 3. Clear Execution Intent

Make it clear whether Claude should execute or read the script.

**Execute** (most common):
```markdown
Run `scripts/analyze.py` to extract fields:
```bash
python scripts/analyze.py input.pdf
```
```

**Read as reference** (rare):
```markdown
See `scripts/analyze.py` for the extraction algorithm.
```

## Script Structure Template

```python
#!/usr/bin/env python3
"""
Script description in one line.

Usage:
    python script.py <input> [--option VALUE]

Example:
    python script.py data.csv --output result.json
"""

import argparse
import json
import sys
from pathlib import Path


def main(input_path: str, output_path: str = None) -> dict:
    """
    Main function with clear docstring.

    Args:
        input_path: Path to input file
        output_path: Optional output path

    Returns:
        dict: Processing results
    """
    # Validate input
    input_file = Path(input_path)
    if not input_file.exists():
        print(f"Error: File not found: {input_path}", file=sys.stderr)
        sys.exit(1)

    # Process
    try:
        result = do_processing(input_file)
    except ValueError as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)

    # Output
    if output_path:
        Path(output_path).write_text(json.dumps(result, indent=2))
    else:
        print(json.dumps(result, indent=2))

    return result


def do_processing(path: Path) -> dict:
    """Actual processing logic."""
    return {"status": "success"}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", help="Input file")
    parser.add_argument("--output", "-o", help="Output file")
    args = parser.parse_args()
    main(args.input, args.output)
```

## Error Messages

Error messages should be specific and actionable.

**Good**:
```python
print(f"Field 'signature_date' not found. Available fields: "
      f"{', '.join(available_fields)}", file=sys.stderr)
```

**Bad**:
```python
print("Error occurred", file=sys.stderr)
```

## Exit Codes

Use consistent exit codes:

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | General error |
| 2 | Invalid arguments |
| 3 | File not found |
| 4 | Validation failed |

## Dependencies

List all required packages in SKILL.md:

```markdown
## Dependencies

Install required packages:

```bash
pip install pandas pdfplumber
```
```

Verify packages are available in the execution environment before relying on them.

## Path Handling

Always use forward slashes and Path objects:

```python
from pathlib import Path

# Good
input_file = Path("scripts/data/input.csv")

# Bad
input_file = "scripts\\data\\input.csv"
```

## Validation Scripts

Every workflow should include a validation script:

```python
#!/usr/bin/env python3
"""Validate output before proceeding."""

import sys

def validate(file_path):
    errors = []
    # Add validation rules
    if not check_required_fields(file_path):
        errors.append("Missing required fields")
    return errors

def main():
    errors = validate(sys.argv[1])
    if errors:
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        sys.exit(1)
    print("OK")

if __name__ == "__main__":
    main()
```

## Output Format

Scripts should output structured data (JSON) for easy parsing:

```python
result = {
    "status": "success",
    "items_processed": 42,
    "warnings": [],
    "output_file": "result.json"
}
print(json.dumps(result, indent=2))
```
