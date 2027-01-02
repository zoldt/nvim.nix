# Shared defaults, dev.schema.conf, flake.homeModules option, and initial { } stubs.
{ lib, ... }:
{
  # flake-parts declares flake.nixosModules but not flake.homeModules; declare it
  # with deferredModule merge semantics so stubs and implementations compose cleanly.
  options.flake.homeModules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = { };
    description = "Home Manager modules.";
  };

  config = {
    # Initial { } stubs so consumers can wire planned exports without defensive shims.
    flake.homeModules.default = { };
    flake.nixosModules.default = { };

    dev.nvim = { };
    dev.schema.conf = { };
  };
}
