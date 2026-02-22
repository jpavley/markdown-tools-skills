# CLAUDE.md

This is a Claude Code plugin that provides markdown formatting
commands using `mdformat` + `mdformat-gfm` + `mdformat-frontmatter`.

## Commands

- `/md-check <file>` — Dry-run check, shows what would change
- `/md-format <file>` — Format a file in-place (creates .bak backup)
- `/md-format-tables <file>` — Format only tables, preserve other content
- `/md-format-dir <directory>` — Format all .md files recursively

## Dependencies

- Python 3.x
- `mdformat` (pip package)
- `mdformat-gfm` (pip package for GFM table support)
- `mdformat-frontmatter` (pip package to preserve YAML frontmatter)

Install with: `pip3 install mdformat mdformat-gfm mdformat-frontmatter`

Or run: `./scripts/install-deps.sh`

## Testing

The `tests/` directory contains 13 graduated test files:

- test-01: Perfect markdown (idempotency test)
- test-02: Minor spacing issues (~10%)
- test-03: Table alignment problems
- test-04: List formatting issues
- test-05: Heading problems
- test-06: Code block edge cases
- test-07: BQ16-realistic structure
- test-08: Links and images in tables
- test-09: Severely broken (~90%)
- test-10: Empty file (edge case)
- test-11: Large file (1000+ lines, 7 tables)
- test-12: YAML frontmatter preservation
- test-13: Embedded HTML blocks and inline HTML
