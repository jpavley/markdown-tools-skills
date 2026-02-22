---
title: Frontmatter Preservation Test
description: Verifies that YAML frontmatter survives mdformat intact
tags:
  - testing
  - frontmatter
  - mdformat
date: 2026-02-22
draft: false
---

# Frontmatter Test Document

This file tests that `mdformat-frontmatter` preserves the YAML block above.
The frontmatter must be byte-identical after formatting.

## Summary Table

| Field | Value | Required |
|---|---|---|
| title | string | yes |
| description | string | yes |
| tags | list | no |
| date | date | yes |

## Key Points

- The `---` fences must remain unchanged
- All YAML keys and values must survive
- Nested YAML (the tags list) must be preserved
- No extra blank lines should appear in the frontmatter

## Code Example

```yaml
---
title: Example
tags:
  - one
  - two
---
```

## Final Paragraph

If the frontmatter block is corrupted, mdformat treated the `---` lines
as thematic breaks (horizontal rules) instead of frontmatter fences.
Installing `mdformat-frontmatter` fixes this.
