# Agent instructions

Standalone Neovim configuration built with
[nvf](https://github.com/NotAShelf/nvf) and
[Den](https://github.com/denful/den) (following Den's `nvf-standalone`
pattern). Consumed as a flake input by
[zoldt/zen](https://github.com/zoldt/zen); see [README.md](README.md) for
exports, layout, and commands.

## Scope and boundaries

This repo owns Trent's portable Neovim configuration, bundled LSPs, formatters,
and treesitter grammars. Put AI agent harnesses and rules in `zoldt/agents.nix`,
other custom packages in `zoldt/packages.nix`, host configs in `zoldt/zen`, and
secrets in `zoldt/secrets.nix`. Never manage Neovim config via `git-sync` or
mutable dotfiles, and never add `zoldt/zen` as a flake input.

## Core principles

- **One way to do each thing.** Follow these rules even when nearby code
  doesn't; update `AGENTS.md` in the same change when a rule changes.
- **Research upstream APIs before writing code.** Check actual public APIs,
  exports, and docs before writing custom wrappers or glue; prefer upstream
  options and helpers and say what you checked if nothing fits.
- **Code is the docs.** Put *why* in comments beside the code; keep
  `README.md` as an export/layout/command map and `AGENTS.md` for rules.
- **Names and formatting.** Use kebab-case for files, modules, aspects, and
  options. Format with `nix fmt` (`alejandra`).

## Look up current docs first

Check live docs via `.mcp.json` or upstream before guessing `nvf` or Den APIs:

- **Context7 MCP** (`https://mcp.context7.com/mcp`):
  - `/notashelf/nvf` — declarative `vim.*` options and standalone builds
  - `/denful/den` — Den aspects, namespaces, `nvf-standalone` tutorial
  - `/denful/import-tree` — module tree auto-discovery
  - `/denful/flake-file` — declarative `flake.nix` generation
- **DeepWiki MCP** (`https://mcp.deepwiki.com/mcp`):
  - `NotAShelf/nvf`
  - `denful/den`
- **Official docs**: https://nvf.notashelf.dev and https://den.denful.dev

## Exported contract and Denful requirements

- **Published exports** (enumerated in [README.md](README.md)):
  - `packages.<system>.default` (runnable via `nix run github:zoldt/nvim.nix`).
  - Den namespace `inputs.den.namespace "nvim" true` (`flake.denful.nvim.default`)
    for consumption by `zoldt/zen`.
- **Denful module requirements**:
  - Follow Den's `nvf-standalone` pattern: resolve the custom `nvf`/`vim`
    class via `den.lib.aspects.resolve` into `nvf.lib.neovimConfiguration` so
    standalone `packages.<system>.default` and `denful.nvim.default` share one
    definition.
  - Do not reuse Home Manager's `programs.neovim`. No `.enable` flags —
    including `nvim.default` installs it.
  - Never export `__functor`-based factories or non-context named-arg factory
    functions directly as top-level keys in `flake.denful.nvim` (Den's
    `namespace.nix` strips `__functor` on import, and `coercedProviderType`
    treats named-arg functions as Den pipeline context bindings).
- **Empty-attrset stubbing**: During initial scaffolding, stub
  `denful.nvim.default` as `{ }` so `zen` can wire it immediately without
  defensive shims.
- **Prefer native `nvf` options** (`vim.*`) over raw Lua blobs or manual
  plugin wiring. Keep LSPs, formatters, and grammars self-contained inside the
  package so `nix run` works on any machine.
- **Declarative `flake.nix`**: Edit `flake-file.inputs` and run
  `nix run .#write-flake`; never hand-edit `flake.nix`.

```text
modules/
  dendritic.nix        # flake-file + den + nvim namespace bootstrap, alejandra formatter
  nvf-integration.nix  # custom nvf/vim class bridge into nvf.lib.neovimConfiguration
  dev-shells/          # repo devShells
  core/                # options, keymaps, editor behavior
  languages/           # LSP, formatter, and treesitter language aspects
  ui/                  # statusline, theme, explorer, UI plugins
  plugins/             # additional nvf plugin aspects
```

## Workflow and verification

- Stage new `.nix` files explicitly by name (`git add <file>`, never
  `git add -A`) — flakes only see Git-tracked files.
- Run `nix fmt` and `nix flake check` before pushing.
- Call reusable CI workflows from [zoldt/.github](https://github.com/zoldt/.github)
  pinned by commit SHA instead of duplicating workflow YAML.
- Land changes on `main` via pull requests on topic branches.
- Use non-interactive shell flags (`cp -f`, `mv -f`, `rm -f`, `rm -rf`,
  `ssh -o BatchMode=yes`).
