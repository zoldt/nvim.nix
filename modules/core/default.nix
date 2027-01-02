# Internal composite Neovim aspect (`den.aspects.neovim`, unexported so
# `flake.denful.dev` exposes only `nvim` and `schema.conf`) and core global
# nvf toggles for LSP, formatting, and treesitter.
{ den, ... }:
{
  den.aspects.neovim = {
    includes = [
      den.aspects.neovim.core
      den.aspects.neovim.languages.nix
    ];

    core.vim = {
      lsp.enable = true;
      languages = {
        enableFormat = true;
        enableTreesitter = true;
      };
    };
  };
}
