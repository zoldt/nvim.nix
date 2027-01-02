# Flake-file, Den, and exported `dev` namespace bootstrap plus repo formatter.
{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.den.flakeModules.dendritic
    (inputs.den.namespace "dev" true)
  ];

  flake-file = {
    description = "Portable nvf Neovim configuration and reusable dev shells";
    # Standardized nixos-unstable tarball URL shared across all zoldt flakes.
    inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
  };

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;
    };
}
