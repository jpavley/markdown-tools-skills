---
description: Dry-run check a markdown file — report formatting issues without modifying
allowed-tools: Read, Bash, AskUserQuestion
---

You are helping the user check a markdown file for formatting issues without modifying it.

**Argument:** `$ARGUMENTS` is the path to a markdown file to check.

## Step 1: Validate Input

If `$ARGUMENTS` is empty or not provided, ask the user:

- "Which markdown file should I check? Provide a file path."

Verify the file exists using the Read tool. If it doesn't exist, tell the user and stop.

## Step 2: Check mdformat Installation

Run:

```bash
which mdformat 2>/dev/null || python3 -m mdformat --version 2>/dev/null
```

If both fail (mdformat is not installed), use AskUserQuestion:

- **Question:** "mdformat is not installed. Install it with pip3?"
- **Options:**
  1. **Yes** — Install mdformat and mdformat-gfm via pip3
  1. **No** — Stop here, I'll install it manually

If yes, run:

```bash
pip3 install mdformat mdformat-gfm mdformat-frontmatter
```

If installation fails, report the error and stop.

## Step 3: Run Dry-Run Check

Run mdformat in check mode:

```bash
mdformat --check "$FILE_PATH" 2>&1
```

**If exit code is 0:** Report "File is already properly formatted. No changes needed."

**If exit code is non-zero:** The file needs formatting. Proceed to Step 4.

## Step 4: Show What Would Change

Create a temporary formatted copy and diff against the original:

```bash
TEMP_FILE=$(mktemp /tmp/mdcheck.XXXXXX.md)
cp "$FILE_PATH" "$TEMP_FILE"
mdformat "$TEMP_FILE" 2>&1
diff -u "$FILE_PATH" "$TEMP_FILE" || true
rm -f "$TEMP_FILE"
```

Present the diff to the user with a brief summary:

- How many lines would change
- What kinds of changes (spacing, table alignment, list markers, etc.)

## Step 5: Check Table Width (BQ16 Convention)

Read the file and check if any table rows exceed 100 characters. If so, warn:

- "Note: N table row(s) exceed 100 characters. mdformat cannot enforce this — it's a project convention. Consider reformatting wide tables as bulleted lists."

This is informational only. mdformat does not handle width limits.

## Step 6: Suggest Next Steps

Tell the user:

- "Run `/md-format <file>` to fix these issues."
- "Run `/md-format-tables <file>` to fix only table formatting."
