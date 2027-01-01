{ inputs, ... }:
{
  imports = [
    # Guarded with `or { }` so flake-file bootstrapping works before flake.nix
    # locks those inputs.
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.den.flakeModules.dendritic or { })
    (inputs.den.namespace "nvim" true)
  ];

  flake-file = {
    description = "Standalone nvf Neovim configuration built with Den";
    inputs = {
      den.url = "github:denful/den";
      flake-file.url = "github:denful/flake-file";
    };
  };

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.alejandra;
    };
}
