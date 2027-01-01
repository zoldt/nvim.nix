{
  perSystem =
    {
      config,
      pkgs,
      self',
      ...
    }:
    {
      devShells = {
        nix = pkgs.mkShell {
          # Bundle Trent's self-contained nvf Neovim alongside Nix LSP and
          # RFC 166 formatting tools so every inheriting project gets the full
          # Nix editing toolchain.
          packages = [
            self'.packages.default
            pkgs.nixd
            pkgs.nixfmt
            pkgs.nixfmt-tree
          ];
        };

        default = config.devShells.nix;
      };
    };
}
