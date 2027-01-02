# Nix language support for nvf with nixd LSP, nixfmt formatting, and treesitter
# bundled inside the Neovim wrapper closure (no Mason).
{ ... }:
{
  dev.languages.nix = {
    description = "Nix language support via nixd, nixfmt, and treesitter";

    vim = {
      lsp.enable = true;

      languages = {
        enableFormat = true;
        enableTreesitter = true;

        nix = {
          enable = true;
          treesitter.enable = true;
          lsp = {
            enable = true;
            servers = [ "nixd" ];
          };
          format = {
            enable = true;
            type = [ "nixfmt" ];
          };
        };
      };
    };
  };
}
