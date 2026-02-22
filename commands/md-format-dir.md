---
description: Format all markdown files in a directory recursively using mdformat
allowed-tools: Read, Edit, Glob, Bash, AskUserQuestion
---

You are helping the user format all markdown files in a directory using mdformat. Each file is backed up before formatting.

**Argument:** `$ARGUMENTS` is the path to a directory to format. Defaults to the current working directory if not provided.

## Step 1: Validate Input

If `$ARGUMENTS` is empty, use the current working directory.

Verify the directory exists by running:

```bash
ls -d "$DIR_PATH" 2>/dev/null
```

If it doesn't exist, tell the user and stop.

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

## Step 3: Find Markdown Files

Use the Glob tool with pattern `**/*.md` in the target directory to find all markdown files.

If no `.md` files are found, report "No markdown files found in `<directory>`." and stop.

## Step 4: Confirm with User

Show the list of files that will be formatted and use AskUserQuestion:

- **Question:** "Format these N markdown files? (backups will be created)"
- **Options:**
  1. **Yes, format all** — Format all listed files
  1. **No, cancel** — Stop without changes

## Step 5: Format Each File

For each markdown file:

1. Check if it needs formatting:

   ```bash
   mdformat --check "$FILE" 2>&1
   ```

1. If already formatted, skip it and count as "clean".

1. If needs formatting:

   - Create backup: `cp "$FILE" "${FILE}.bak"`
   - Format: `mdformat "$FILE" 2>&1`
   - Count as "changed"

1. If formatting errors occur, count as "error" and continue to next file.

## Step 6: Fix Bare Fenced Code Blocks (MD040)

For each formatted file, read it and look for opening fences with no language tag (lines that are exactly ```` ``` ```` with nothing after). For each bare fence:

1. Read the content inside the fence block
1. Infer the language from the content (shell commands → `bash`, Python → `python`, JSON → `json`, YAML → `yaml`, JavaScript → `javascript`, HTML → `html`, CSS → `css`, SQL → `sql`, Swift → `swift`, ambiguous → `text`)
1. Use the Edit tool to add the language tag to the opening fence

Track total fences tagged across all files.

## Step 7: Report Summary

Report:

- **Total files found:** N
- **Already clean:** N (no changes needed)
- **Formatted:** N (backed up and reformatted)
- **Errors:** N (if any, list the files and errors)

Tell the user: "All `.bak` backup files were created alongside the originals."
