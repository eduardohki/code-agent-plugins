# gleam-lsp

Gleam language server for Claude Code, providing code intelligence, diagnostics, and refactoring for `.gleam` files.

## Prerequisites

Requires [Gleam](https://gleam.run/getting-started/installing/) on your `PATH`, since the language server ships with the compiler.

## Install

```sh
/plugin marketplace add eduardohki/code-agent-plugins
/plugin install gleam-lsp@runlevel0
```

## Notes

The server resolves modules and dependencies from `gleam.toml`, so open Claude Code at the root of a Gleam project.

Pairs with [`gleam-dev`](../gleam-dev) for skills on writing idiomatic Gleam.
