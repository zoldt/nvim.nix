# Shared flake option declarations and empty-attrset stubs so consumers can
# wire exports without defensive shims.
{ lib, ... }:
{
  # flake-parts does not declare flake.homeModules; declare it here instead of
  # adding a home-manager flake input so dev.nix keeps zero extra dependencies.
  options.flake.homeModules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = { };
    description = "Home Manager modules exported by this flake.";
  };

  config = {
    # Stubbed until shared schema options are needed; homeModules.default,
    # nixosModules.default, and dev.nvim are defined in nvf-integration.nix.
    dev.schema.conf = { };
  };
}
