# Reusable Nix project dev shell bundling Trent's portable nvf Neovim and Nix tooling.
{ ... }:
{
  perSystem =
    {
      config,
      pkgs,
      self',
      ...
    }:
    {
      devShells.nix = pkgs.mkShell {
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
