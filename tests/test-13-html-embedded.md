# Embedded HTML Test

This file tests whether mdformat preserves raw HTML blocks and inline HTML.

## Collapsible Section

<details>
<summary>Click to expand</summary>

This content is inside a `<details>` block.

- Item one
- Item two
- Item three

</details>

## Div Block with Attributes

<div class="warning" id="notice">

**Warning:** This paragraph is inside a `<div>` with attributes.
The div tags and their attributes must survive formatting.

</div>

## Inline HTML

This paragraph has a line break<br>right here.

Use <kbd>Ctrl</kbd>+<kbd>C</kbd> to copy text.

Water is H<sub>2</sub>O and the formula is x<sup>2</sup> + y<sup>2</sup>.

## HTML Table vs GFM Table

An HTML table:

<table>
<tr><th>Name</th><th>Role</th></tr>
<tr><td>Alice</td><td>Engineer</td></tr>
<tr><td>Bob</td><td>Designer</td></tr>
</table>

A GFM markdown table:

| Name | Role |
|---|---|
| Alice | Engineer |
| Bob | Designer |

## Mixed Content

<div>

### Heading Inside Div

A paragraph with **bold** and *italic* inside a div.

| Key | Value |
|---|---|
| one | 1 |
| two | 2 |

</div>

## Final Paragraph

All HTML blocks and inline HTML above should be preserved unchanged
after formatting. Only the markdown portions should be normalized.
