{
  dev.languages.nix.vim.languages.nix = {
    enable = true;
    # Override nvf's nil/alejandra defaults with nixd and RFC 166 nixfmt to
    # match the repo formatter and Nix dev shell tooling.
    lsp.servers = [ "nixd" ];
    format.type = [ "nixfmt" ];
  };
}
