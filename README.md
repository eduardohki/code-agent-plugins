# code-agent-plugins

[![Claude Certified Architect - Foundations](https://img.shields.io/badge/Claude_Certified-Architect-D97757?logo=claude&logoColor=white)](https://www.credly.com/badges/588593bd-d4a6-49d2-9919-aeb677c3d609)

Personal Claude Code plugin marketplace, also consumable by the `skills` CLI tool for other coding agents (OpenCode, Pi, etc.).

## Plugins

| Plugin | Description |
| --- | --- |
| [`engineering-practices`](./plugins/engineering-practices) | Skills covering software engineering practices like requirements, BDD, work decomposition, and delivery flow. |
| [`gleam-lsp`](./plugins/gleam-lsp) | Gleam language server for code intelligence, diagnostics, and refactoring. |

## Install in Claude Code

Add this repo as a marketplace, then install any plugin from the table above:

```sh
/plugin marketplace add eduardohki/code-agent-plugins
/plugin install <plugin>@runlevel0
```

Or run `/plugin` to browse and install interactively.

## Use with the `skills` CLI

```sh
npx skills add eduardohki/code-agent-plugins
```

## Credits

The [`shape-features`](./plugins/engineering-practices/skills/shape-features) skill draws on the [Dojo Consortium](https://dojoconsortium.org/docs/) body of work on engineering practices, used under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
