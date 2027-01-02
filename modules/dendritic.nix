# Flake-file, Den, and exported `dev` namespace bootstrap, plus RFC 166 formatter.
{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.den.flakeModule
    (inputs.den.namespace "dev" true)
  ];

  flake-file.inputs = {
    # Override flake-file's nixpkgs-unstable default with nixos-unstable.
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    den.url = "github:denful/den";
  };

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;
    };
}
