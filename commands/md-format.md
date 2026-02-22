---
description: Format a markdown file in-place using mdformat (creates .bak backup first)
allowed-tools: Read, Edit, Bash, AskUserQuestion
---

You are helping the user format a markdown file using mdformat. This modifies the file in-place after creating a backup.

**Argument:** `$ARGUMENTS` is the path to a markdown file to format.

## Step 1: Validate Input

If `$ARGUMENTS` is empty or not provided, ask the user:

- "Which markdown file should I format? Provide a file path."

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

## Step 3: Check If Already Formatted

Run:

```bash
mdformat --check "$FILE_PATH" 2>&1
```

If exit code is 0, report "File is already properly formatted. No changes needed." and stop.

## Step 4: Create Backup

Copy the original file to a `.bak` backup:

```bash
cp "$FILE_PATH" "${FILE_PATH}.bak"
```

Tell the user: "Backup created at `<file>.bak`"

## Step 5: Format the File

Run mdformat in-place:

```bash
mdformat "$FILE_PATH" 2>&1
```

If mdformat returns an error, report it and tell the user the backup is intact.

## Step 6: Fix Bare Fenced Code Blocks (MD040)

Read the formatted file and look for opening fences that have no language tag (lines that are exactly ```` ``` ```` with nothing after). For each bare fence:

1. Read the content inside the fence block
1. Infer the language from the content:
   - Shell commands (`cp`, `ls`, `mkdir`, `pip3`, `which`, `mdformat`, `diff`, `rm`, etc.) → `bash`
   - Python code (`import`, `def`, `class`, `print`, etc.) → `python`
   - JSON (`{`, `[`, with quotes and colons) → `json`
   - YAML (key-value pairs with colons, indented lists with `-`) → `yaml`
   - JavaScript (`const`, `let`, `var`, `function`, `=>`) → `javascript`
   - TypeScript (same as JS plus type annotations) → `typescript`
   - HTML (`<div>`, `<table>`, etc.) → `html`
   - CSS (`{`, selectors, properties like `color:`, `margin:`) → `css`
   - SQL (`SELECT`, `INSERT`, `CREATE`, etc.) → `sql`
   - Swift (`func`, `let`, `var`, `struct`, `class` with Swift patterns) → `swift`
   - If truly ambiguous, use `text`
1. Use the Edit tool to add the language tag to the opening fence

Report how many fences were tagged and what languages were assigned.

If no bare fences are found, skip this step silently.

## Step 7: Show What Changed

Diff the backup against the formatted file:

```bash
diff -u "${FILE_PATH}.bak" "$FILE_PATH" || true
```

Summarize the changes:

- How many lines changed
- What kinds of changes were made (spacing, table alignment, list markers, heading style, etc.)

## Step 8: Verify Idempotency

Run the check again to confirm:

```bash
mdformat --check "$FILE_PATH" 2>&1
```

If exit code is 0: "Formatting complete. File passes mdformat check."
If exit code is non-zero: "Warning: File still has formatting issues after mdformat. This may indicate a complex edge case."

## Step 9: Report

Tell the user:

- What was changed (brief summary)
- Backup location
- "Run the command again to verify idempotency (should report 'already formatted')."
