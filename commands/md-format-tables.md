---
description: Format only tables in a markdown file, leaving other content untouched
allowed-tools: Read, Bash, AskUserQuestion
---

You are helping the user format only the tables in a markdown file, leaving all other content untouched. This uses mdformat on a temp copy and applies only table-region changes back.

**Argument:** `$ARGUMENTS` is the path to a markdown file to format tables in.

## Step 1: Validate Input

If `$ARGUMENTS` is empty or not provided, ask the user:

- "Which markdown file should I format tables in? Provide a file path."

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

## Step 3: Create Backup

Copy the original file to a `.bak` backup:

```bash
cp "$FILE_PATH" "${FILE_PATH}.bak"
```

## Step 4: Format Tables Only

Run this embedded Python script to extract only table-region changes from mdformat output:

```bash
python3 -c "
import subprocess, tempfile, shutil, difflib, re, sys

original_path = sys.argv[1]

# Read original
with open(original_path, 'r') as f:
    original_lines = f.readlines()

# Create temp copy and format it
with tempfile.NamedTemporaryFile(mode='w', suffix='.md', delete=False) as tmp:
    tmp.writelines(original_lines)
    tmp_path = tmp.name

subprocess.run(['mdformat', tmp_path], capture_output=True)

with open(tmp_path, 'r') as f:
    formatted_lines = f.readlines()

import os
os.unlink(tmp_path)

# Identify table regions in original (lines starting with |)
def is_table_line(line):
    stripped = line.strip()
    return stripped.startswith('|') and stripped.endswith('|')

def find_table_regions(lines):
    regions = []
    in_table = False
    start = 0
    for i, line in enumerate(lines):
        if is_table_line(line):
            if not in_table:
                start = i
                in_table = True
        else:
            if in_table:
                regions.append((start, i))
                in_table = False
    if in_table:
        regions.append((start, len(lines)))
    return regions

orig_regions = find_table_regions(original_lines)
fmt_regions = find_table_regions(formatted_lines)

if not orig_regions:
    print('NO_TABLES_FOUND')
    sys.exit(0)

# Use difflib to create a merged result: formatted tables, original everything else
# Strategy: replace original table regions with formatted table regions
result = list(original_lines)

# Match regions by position (assumes same number and order)
if len(orig_regions) == len(fmt_regions):
    # Work backwards so indices stay valid
    for (os_start, os_end), (fs_start, fs_end) in reversed(list(zip(orig_regions, fmt_regions))):
        fmt_table = formatted_lines[fs_start:fs_end]
        result[os_start:os_end] = fmt_table
else:
    # Fallback: if region counts differ, format changed structure significantly
    # Just use the formatted tables by position mapping
    print('TABLE_COUNT_MISMATCH')
    # Still try our best with available regions
    count = min(len(orig_regions), len(fmt_regions))
    for i in range(count - 1, -1, -1):
        os_start, os_end = orig_regions[i]
        fs_start, fs_end = fmt_regions[i]
        fmt_table = formatted_lines[fs_start:fs_end]
        result[os_start:os_end] = fmt_table

with open(original_path, 'w') as f:
    f.writelines(result)

# Show what changed
changed = 0
for orig, new in zip(original_lines, result):
    if orig != new:
        changed += 1
changed += abs(len(original_lines) - len(result))
print(f'TABLES_FORMATTED:{changed}')
" "$FILE_PATH" 2>&1
```

Handle the output:

- **NO_TABLES_FOUND** — Tell user: "No tables found in this file."
- **TABLE_COUNT_MISMATCH** — Warn: "Table structure changed significantly. Applied best-effort table formatting."
- **TABLES_FORMATTED:N** — Report how many lines changed.

## Step 5: Show What Changed

Diff the backup against the updated file:

```bash
diff -u "${FILE_PATH}.bak" "$FILE_PATH" || true
```

Summarize: Only table regions should show changes. If non-table content changed, warn the user.

## Step 6: Report

Tell the user:

- How many tables were reformatted
- Backup location
- "Non-table content was preserved unchanged."
