{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.den.flakeModules.dendritic
    (inputs.den.namespace "dev" true)
  ];

  # Keep zero zoldt/* inputs so dev.nix stays public, acyclic, and usable
  # directly in external or work flakes without private credentials.
  flake-file = {
    description = "Trent's portable nvf Neovim configuration and reusable Den dev shells";
    inputs = {
      nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
      den.url = "github:denful/den";
      flake-file.url = "github:denful/flake-file";
    };
  };

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;
    };
}
