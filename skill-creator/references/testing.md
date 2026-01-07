# Testing Skills

Build evaluations BEFORE writing extensive documentation. This ensures your skill solves real problems.

## Evaluation-Driven Development

1. **Identify gaps**: Run Claude on tasks without a skill. Document failures.
2. **Create evaluations**: Build 3+ scenarios that test these gaps.
3. **Establish baseline**: Measure Claude's performance without the skill.
4. **Write minimal instructions**: Just enough to pass evaluations.
5. **Iterate**: Execute, compare, refine.

## Evaluation Structure

```json
{
  "skills": ["my-skill-name"],
  "query": "Extract all text from this PDF and save to output.txt",
  "files": ["test-files/document.pdf"],
  "expected_behavior": [
    "Successfully reads the PDF file",
    "Extracts text from all pages",
    "Saves to output.txt in readable format"
  ]
}
```

## Testing Across Models

Skills effectiveness depends on the underlying model. Test with all models you plan to use.

### Model-Specific Considerations

| Model | Characteristic | Adjustment |
|-------|----------------|------------|
| **Haiku** | Fast, economical | May need more guidance |
| **Sonnet** | Balanced | Good default target |
| **Opus** | Powerful reasoning | Avoid over-explaining |

### Testing Checklist

```
- [ ] Tested with Haiku
- [ ] Tested with Sonnet
- [ ] Tested with Opus
- [ ] Instructions work across all models
```

## What to Test

### 1. Skill Discovery

Does the skill trigger when it should?

```
Test: Ask about [topic the skill handles]
Expected: Skill is loaded and used
```

### 2. Skill Non-Triggering

Does the skill stay quiet when irrelevant?

```
Test: Ask about unrelated topic
Expected: Skill is NOT loaded
```

### 3. Happy Path

Does the skill work for common cases?

```
Test: Standard use case with good input
Expected: Correct output, no errors
```

### 4. Edge Cases

Does the skill handle unusual inputs?

```
Test: Empty input, large files, special characters
Expected: Graceful handling or clear error
```

### 5. Error Recovery

Does the skill help when things go wrong?

```
Test: Cause an expected error
Expected: Clear error message with solution
```

## Iterative Development with Claude

Work with Claude A to create a skill, then test with Claude B.

### Process

1. **Complete a task with Claude A** without a skill
   - Note what context you provide
   - Identify reusable patterns

2. **Ask Claude A to create a skill**
   - "Create a skill that captures this pattern"
   - Review for conciseness

3. **Test with Claude B** (fresh instance with skill)
   - Give real tasks
   - Observe behavior
   - Note failures

4. **Return to Claude A**
   - Share what Claude B struggled with
   - Refine the skill

5. **Repeat**

## Observing Skill Usage

Watch how Claude navigates your skill:

| Observation | Indicates |
|-------------|-----------|
| Unexpected file order | Structure not intuitive |
| Missed references | Links need to be more prominent |
| Overreliance on one file | Content should be in SKILL.md |
| Ignored files | May be unnecessary |

## Testing Validation Loops

For skills with validation:

```
Test 1: Valid input → should pass validation
Test 2: Invalid input → should fail with specific error
Test 3: Fix error → should pass on retry
```

## Gathering Team Feedback

If sharing with a team:

1. Share the skill
2. Observe their usage
3. Ask:
   - Does it activate when expected?
   - Are instructions clear?
   - What's missing?
4. Incorporate feedback

## Sample Test Cases

### For a PDF Processing Skill

```
Test 1: Extract text from single-page PDF
Test 2: Extract text from multi-page PDF
Test 3: Extract tables from PDF with tables
Test 4: Handle scanned PDF (should suggest OCR)
Test 5: Handle password-protected PDF (clear error)
Test 6: Handle corrupted PDF (graceful failure)
```

### For a Data Analysis Skill

```
Test 1: Simple query on known dataset
Test 2: Complex join across tables
Test 3: Query with invalid column name (helpful error)
Test 4: Query returning no results (clear message)
Test 5: Very large result set (handles pagination)
```
