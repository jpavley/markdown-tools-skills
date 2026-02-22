---
description: Format all markdown files in a directory recursively using mdformat
allowed-tools: Read, Glob, Bash, AskUserQuestion
---

You are helping the user format all markdown files in a directory using mdformat. Each file is backed up before formatting.

**Argument:** `$ARGUMENTS` is the path to a directory to format. Defaults to the current working directory if not provided.

## Step 1: Validate Input

If `$ARGUMENTS` is empty, use the current working directory.

Verify the directory exists by running:
```
ls -d "$DIR_PATH" 2>/dev/null
```

If it doesn't exist, tell the user and stop.

## Step 2: Check mdformat Installation

Run:
```
which mdformat 2>/dev/null || python3 -m mdformat --version 2>/dev/null
```

If both fail (mdformat is not installed), use AskUserQuestion:
- **Question:** "mdformat is not installed. Install it with pip3?"
- **Options:**
  1. **Yes** — Install mdformat and mdformat-gfm via pip3
  2. **No** — Stop here, I'll install it manually

If yes, run:
```
pip3 install mdformat mdformat-gfm mdformat-frontmatter
```

If installation fails, report the error and stop.

## Step 3: Find Markdown Files

Use the Glob tool with pattern `**/*.md` in the target directory to find all markdown files.

If no `.md` files are found, report "No markdown files found in `<directory>`." and stop.

## Step 4: Confirm with User

Show the list of files that will be formatted and use AskUserQuestion:
- **Question:** "Format these N markdown files? (backups will be created)"
- **Options:**
  1. **Yes, format all** — Format all listed files
  2. **No, cancel** — Stop without changes

## Step 5: Format Each File

For each markdown file:

1. Check if it needs formatting:
   ```
   mdformat --check "$FILE" 2>&1
   ```

2. If already formatted, skip it and count as "clean".

3. If needs formatting:
   - Create backup: `cp "$FILE" "${FILE}.bak"`
   - Format: `mdformat "$FILE" 2>&1`
   - Count as "changed"

4. If formatting errors occur, count as "error" and continue to next file.

## Step 6: Report Summary

Report:
- **Total files found:** N
- **Already clean:** N (no changes needed)
- **Formatted:** N (backed up and reformatted)
- **Errors:** N (if any, list the files and errors)

Tell the user: "All `.bak` backup files were created alongside the originals."
