# markdown-tools-skills

A Claude Code plugin for formatting markdown files using
[mdformat](https://github.com/executablebooks/mdformat) +
[mdformat-gfm](https://github.com/hukkin/mdformat-gfm).

## Why?

Xcode has no markdown table formatter, and the Source Editor Extension
approach is too complex. This plugin wraps Python CLI tools into
Claude Code slash commands for quick, reliable markdown formatting.

## Installation

### 1. Install Python dependencies

```bash
pip3 install mdformat mdformat-gfm
```

Or run the install script:

```bash
./scripts/install-deps.sh
```

### 2. Enable the plugin

Add to your project's `.claude/settings.local.json`:

```json
{
  "enabledPlugins": [
    "/path/to/markdown-tools-skills"
  ]
}
```

## Commands

### `/md-check <file>`

Dry-run check — reports formatting issues without modifying the file.

- Shows a diff of what would change
- Warns about table rows exceeding 100 characters (BQ16 convention)
- Suggests `/md-format` or `/md-format-tables` to fix

### `/md-format <file>`

Format an entire markdown file in-place.

- Creates a `.bak` backup before modifying
- Runs `mdformat` for CommonMark + GFM compliance
- Reports what changed with a brief diff summary
- Verifies idempotency after formatting

### `/md-format-tables <file>`

Format only tables, leaving all other content untouched.

- Creates a `.bak` backup
- Formats a temp copy with mdformat
- Extracts only table-region changes via difflib
- Applies table changes to the original file

### `/md-format-dir [directory]`

Format all `.md` files in a directory recursively.

- Shows the file list and asks for confirmation
- Backs up each file before formatting
- Reports: already clean, formatted, and errors

## Auto-Install

All commands detect if `mdformat` is missing and offer to install
it via pip3. You don't need to pre-install anything — just run a
command and it will prompt you.

## Test Files

The `tests/` directory contains 11 files with graduated quality
levels for exercising all formatting dimensions:

- **test-01-perfect.md** — Idempotency test (100% correct)
- **test-02-minor-spacing.md** — Extra blank lines, trailing spaces
- **test-03-tables-alignment.md** — Misaligned table columns
- **test-04-lists.md** — Mixed bullet markers, bad nesting
- **test-05-headings.md** — Trailing hashes, missing blank lines
- **test-06-code-blocks.md** — Pipes in backticks, missing language
- **test-07-bq16-realistic.md** — Mirrors BQ16 CLAUDE.md structure
- **test-08-links-and-images.md** — Links in table cells
- **test-09-severe.md** — ~90% broken, every convention violated
- **test-10-empty.md** — 0 bytes (edge case)
- **test-11-large.md** — 1000+ lines, 7 large tables

## Design Decisions

- **Plugin, not project commands** — Reusable across any project
- **mdformat + mdformat-gfm** — CommonMark-compliant, GFM tables
- **Backup before modify** — Every destructive command creates `.bak`
- **Table-only via diff** — mdformat has no table-only mode; we
  extract table-region diffs from a fully formatted temp copy
- **Embedded Python** — Table-diff logic lives in the command
  markdown; no external script files needed
- **Auto-install** — All commands detect missing tools and offer
  to install

## License

MIT
