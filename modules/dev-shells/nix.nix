# Reusable Nix dev shell bundling Trent's portable nvf Neovim alongside Nix
# LSP and formatting tools so spoke repos can inherit via inputsFrom.
{
  perSystem =
    {
      config,
      pkgs,
      self',
      ...
    }:
    {
      devShells.nix = pkgs.mkShellNoCC {
        packages = [
          self'.packages.default
          pkgs.nixd
          pkgs.nixfmt
          pkgs.nixfmt-tree
        ];
      };

      devShells.default = config.devShells.nix;
    };
}
