#!/bin/bash
# The language server ships with the gleam compiler; without it on PATH the
# LSP silently does nothing. Report the version, or warn. Never install.

if command -v gleam >/dev/null 2>&1; then
    echo "[gleam-lsp] $(gleam --version)"
    exit 0
fi

echo "[gleam-lsp] gleam not found on PATH, so the language server cannot start."
echo "[gleam-lsp] Install it: https://gleam.run/getting-started/installing/"
exit 0
