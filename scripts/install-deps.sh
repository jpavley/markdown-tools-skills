#!/bin/bash
# Install dependencies for markdown-tools-skills plugin
# Requires: Python 3.x with pip

set -e

echo "Installing mdformat, mdformat-gfm, and mdformat-frontmatter..."

if command -v pip3 &>/dev/null; then
    pip3 install mdformat mdformat-gfm mdformat-frontmatter
elif command -v pip &>/dev/null; then
    pip install mdformat mdformat-gfm mdformat-frontmatter
else
    echo "Error: pip3/pip not found. Install Python 3 first."
    exit 1
fi

# Verify installation
if command -v mdformat &>/dev/null; then
    echo "Success! mdformat $(mdformat --version) installed."
else
    echo "mdformat installed but not on PATH."
    echo "Try: python3 -m mdformat --version"
fi
