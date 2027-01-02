# Agent instructions

Public greenfield [Den](https://github.com/denful/den) flake owning Trent's
portable [nvf](https://github.com/NotAShelf/nvf) Neovim configuration (following
Den's `nvf-standalone` pattern) and reusable project dev shells that bundle that
Neovim into every shell. Consumed as a flake input by
[zoldt/zen](https://github.com/zoldt/zen), spoke repos, and external/work
projects; see [README.md](README.md) for exports, layout, and commands.

## Scope and boundaries

This repo owns Trent's portable Neovim configuration (with LSPs, formatters,
linters, and treesitter grammars bundled in its Nix wrapper closure) and
reusable dev shells (`devShells.<system>.nix`, aliased to `default`, plus
future language dev shells). It MUST keep **zero `zoldt/*` flake inputs** so it
stays public, acyclic, and consumable anywhere without private credentials. Put
AI harnesses and rules in `zoldt/agents.nix`, non-AI packages in
`zoldt/packages.nix`, host configs in `zoldt/zen`, and secrets in
`zoldt/secrets.nix`. Never manage Neovim config via `git-sync` or mutable
dotfiles, and never add `zoldt/zen` as a flake input.

## Core principles

- **One way to do each thing.** Follow these rules even when nearby code
  doesn't; update `AGENTS.md` in the same change when a rule changes. Ask
  before introducing a new recurring convention.
- **Research upstream APIs before writing code.** Inspect actual public APIs,
  top-level exports, helpers, and live docs before writing custom code,
  wrappers, or glue — do not stop at the first snippet that appears to work.
  Prefer nixpkgs packages, upstream NixOS / Home Manager options, Den
  batteries (`den.batteries.*`), and built-in library helpers over custom code.
  Do not write shell scripts or wrapper boilerplate when a pure flake output
  (`flake.*` + `nix eval --raw`) or direct runnable package (`packages.<name>`)
  already fits. When nothing upstream fits, briefly state what docs or exports
  you checked and why before writing custom code.
- **Code is the docs.** Put *why* in comments beside the code; keep
  `README.md` as an export/layout/command map and `AGENTS.md` for rules.
- **Names and formatting.** Use kebab-case for files, modules, aspects, and
  options. Format with `nix fmt` (`pkgs.nixfmt-tree`, official RFC 166
  `nixfmt` with `[ whitespace ]` and `{ whitespace }`). `flake-file.formatter`
  uses its built-in default `pkgs: pkgs.nixfmt` — do not override it.
- **Scope and verification.** Treat docs-only requests as docs-only, keep
  rules with the component that owns them, and verify the requested outcome on
  the affected target before calling it fixed (reporting separately what was
  edited, checked, and activated).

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
  - `packages.<system>.default` (runnable via `nix run github:zoldt/dev.nix`).
  - `devShells.<system>.nix` (aliased to `devShells.<system>.default`).
  - Standard modules (single source of truth): `homeModules.default` and
    `nixosModules.default` exposing `dev.nvim.enable` and `dev.nvim.package`.
  - Thin Den namespace wrappers via `inputs.den.namespace "dev" true`
    (`flake.denful.dev.{nvim,schema.conf}`).
  - `formatter.<system>` (`pkgs.nixfmt-tree`).
- **Neovim LSPs, formatters & linters via Nix (NO Mason)**:
  - The `nvf` configuration owns installing all LSPs, formatters, linters, and
    treesitter grammars declaratively via Nix inside the Neovim wrapper closure
    (`vim.languages.*`, `vim.lsp.presets.*`,
    `vim.formatter.conform-nvim.presets.*`, and `vim.extraPackages` — `nvf`'s
    equivalent of `programs.neovim.extraPackages`).
  - Never use Mason or imperative downloads; never assume LSPs or formatters
    exist globally on host `PATH`.
  - For Nix, enable global `nvf` toggles (`vim.lsp.enable = true`,
    `vim.languages.enableFormat = true`, `vim.languages.enableTreesitter = true`)
    alongside `vim.languages.nix.lsp.servers = [ "nixd" ]` and
    `vim.languages.nix.format.type = [ "nixfmt" ]`.
  - Prefer native `nvf` options (`vim.*`) over raw Lua blobs or manual plugin
    wiring.
- **Dev shell convention**:
  - `modules/dev-shells/nix.nix` exposes `devShells.<system>.nix` (aliased to
    `devShells.<system>.default`) and bundles `self'.packages.default` (Neovim)
    alongside `pkgs.nixd`, `pkgs.nixfmt`, and `pkgs.nixfmt-tree`.
  - Every future dev shell added here (e.g. `devShells.<system>.<lang>`) MUST
    include `self'.packages.default` so Trent's Neovim is always available
    inside the shell.
- **Dual export & Denful module requirements**:
  - Follow Den's `nvf-standalone` pattern: resolve the custom `nvf`/`vim`
    class via `den.lib.aspects.resolve` into `nvf.lib.neovimConfiguration` so
    `packages.<system>.default`, `devShells.<system>.nix`,
    `homeModules.default`, `nixosModules.default`, and `denful.dev.nvim` share
    one single Neovim definition. Note that upstream `nvf-standalone` still
    uses deprecated `den.lib.parametric.fixedTo` and omits class descriptions —
    omit `fixedTo` and always declare `den.classes.{nvf,vim}.description`.
  - Keep internal composite Neovim aspects under `den.aspects.*` (not
    exported) so `flake.denful.dev` exposes only `nvim` and `schema.conf`.
  - `homeModules.default` and `nixosModules.default` are the **single source of
    truth** exposing `dev.nvim.enable` and `dev.nvim.package` (never delegate
    to Home Manager's or NixOS's `programs.neovim`). Declare
    `options.flake.homeModules = lib.mkOption { type = lib.types.lazyAttrsOf lib.types.deferredModule; default = { }; };`
    in `modules/defaults.nix` (`flake-parts` does not declare
    `flake.homeModules`) and give `homeModules.default` / `nixosModules.default`
    explicit `key` strings (e.g. `key = "dev.nix#homeModules.default"`) so
    imports via both `homeManager` and `provides.to-users.homeManager`
    deduplicate cleanly.
  - Register custom classes (`nvf`, `vim`) with explicit `description` strings
    (required by Den's `classSchemaType`).
  - Thin `denful.dev.nvim` wraps `homeModules.default` and sets
    `dev.nvim.enable = true` on both top-level `homeManager` (for user or
    standalone home inclusion) and `provides.to-users.homeManager` (for host
    inclusion targeting hosted users). Inclusion activates the Den aspect.
  - Use direct nesting for new sub-aspects (e.g. `dev.languages.nix`),
    reserving `provides` for cross-entity routing (`provides.to-users.homeManager`).
  - Never export `__functor`-based factories or non-context named-arg factory
    functions directly as top-level keys in `flake.denful.dev` (Den's
    `namespace.nix` strips `__functor` on import, and `coercedProviderType`
    treats named-arg functions as Den pipeline context bindings).
- **Empty-attrset stubbing**: During initial scaffolding, stub
  `homeModules.default`, `nixosModules.default`, `denful.dev.nvim`, and
  `denful.dev.schema.conf` as `{ }` so `zen` can wire them immediately without
  defensive shims.
- **Auto-discovery (`import-tree`) & layout**: Every `.nix` file under
  `modules/` is imported automatically; prefix helper files or directories
  imported explicitly with `_` so `import-tree` skips them. Keep flake/Den
  wiring flat in `modules/` and put implementation details (including
  `dev-shells/`, never installed system-wide) in domain directories. Any module
  that only exists to provide a function for other modules must live in a
  `lib/` (auto-imported, exposing `flake.lib.*` / `den.lib.*`) or `_lib/`
  (skipped by `import-tree`, imported explicitly) directory, named
  `<function-name>.nix` in kebab-case matching the function it provides.
- **Flake output placement**: Use `flake.*` (no `perSystem`) for pure
  system-independent outputs; use `perSystem` for repo utilities
  (`devShells.*`, `formatter = pkgs.nixfmt-tree`, standalone runnable
  `packages.<name>`). Expose runnable scripts/CLIs directly as
  `packages.<name>` rather than adding redundant `apps.<name>` wrappers.
- **Den & NixOS gotchas**:
  - Keep `imports = [ ... ];` at the top level of a NixOS / Home Manager / nvf
    module, never inside `lib.mkMerge`.
  - Use `dev.schema.conf` / `den.schema.conf` for single-valued scalar options;
    reserve `den.attributes` for multi-producer pools (readers always receive
    a list).
  - Never write defensive `lib.optional` existence-check shims for sibling
    exports; rely on `{ }` stubs and real contracts.
- **Standard `nixpkgs` URL & declarative `flake.nix`**: Set
  `flake-file.inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";`
  and use `github:denful/flake-file` (not the legacy `github:vic/flake-file`
  redirect). Bootstrap a fresh repo once with
  `nix flake init -t github:denful/flake-file#dendritic` (or a minimal
  bootstrap `flake.nix` refreshed with `nix run .#write-flake`); thereafter
  edit `flake-file.inputs` and run `nix run .#write-flake` — never hand-edit
  `flake.nix`. Leave `flake-file.formatter` at its built-in default
  (`pkgs: pkgs.nixfmt`).

```text
modules/
  dendritic.nix        # flake-file + den + dev namespace bootstrap, nixfmt-tree formatter
  defaults.nix         # shared defaults, dev.schema.conf, and { } stubs
  nvf-integration.nix  # custom nvf/vim class bridge into nvf.lib.neovimConfiguration
  lib/ / _lib/         # function-only helpers named <function-name>.nix (kebab-case)
  dev-shells/          # reusable devShells (nix.nix: nvim, nixd, nixfmt, nixfmt-tree)
  core/                # options, keymaps, editor behavior
  languages/           # LSP, formatter, linter, and treesitter language aspects
  ui/                  # statusline, theme, explorer, UI plugins
  plugins/             # additional nvf plugin aspects
```

## Workflow and verification

- Stage new `.nix` files explicitly by name (`git add <file>`, never
  `git add -A`) — flakes only see Git-tracked files.
- Run `nix fmt` and `nix flake check` (including `check-flake-file`) before
  pushing.
- Call reusable CI workflows from [zoldt/.github](https://github.com/zoldt/.github)
  pinned by commit SHA instead of duplicating workflow YAML.
- Land changes on `main` via pull requests on topic branches.
- Use non-interactive shell flags (`cp -f`, `mv -f`, `rm -f`, `rm -rf`,
  `ssh -o BatchMode=yes`).
