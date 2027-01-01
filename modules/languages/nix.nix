{ nvim, ... }:
{
  nvim.default.includes = [ nvim.languages.provides.nix ];

  nvim.languages.provides.nix.vim.languages.nix = {
    enable = true;
    # Match the repo's nixd LSP and alejandra formatter rather than nvf's nil default.
    lsp.servers = [ "nixd" ];
    format.type = [ "alejandra" ];
  };
}
