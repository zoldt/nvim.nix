# Nix language support for nvf with nixd and nixfmt bundled inside the Nix
# wrapper closure (no Mason or host PATH assumptions).
{
  den.aspects.neovim.languages.nix.vim.languages.nix = {
    enable = true;
    lsp.servers = [ "nixd" ];
    format.type = [ "nixfmt" ];
  };
}
