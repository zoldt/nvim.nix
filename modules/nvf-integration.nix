# Custom nvf/vim class bridge into nvf.lib.neovimConfiguration, single-source
# Home Manager and NixOS modules, and thin denful.dev.nvim Den aspect wrapper.
{
  den,
  inputs,
  lib,
  ...
}@top:
let
  mkNvimOptions = pkgs: description: {
    enable = lib.mkEnableOption "Trent's portable nvf Neovim";

    package = lib.mkOption {
      type = lib.types.package;
      default = top.config.flake.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "inputs.dev.packages.\${pkgs.stdenv.hostPlatform.system}.default";
      inherit description;
    };
  };
in
{
  flake-file.inputs.nvf = {
    url = "github:notashelf/nvf";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.classes = {
    nvf.description = "Standalone nvf Neovim configuration class";
    vim.description = "nvf vim options class forwarded into nvf.vim";
  };

  den.lib.nvf = {
    package =
      pkgs: vimAspect:
      (inputs.nvf.lib.neovimConfiguration {
        inherit pkgs;
        modules = [ (den.lib.nvf.module vimAspect) ];
      }).neovim;

    module =
      vimAspect:
      let
        # Forward `vim` class contributions into `nvf`'s top-level `vim` option.
        vimClass =
          { aspect-chain }:
          den.batteries.forward {
            each = lib.singleton true;
            fromClass = _: "vim";
            intoClass = _: "nvf";
            intoPath = _: [ "vim" ];
            fromAspect = _: lib.head aspect-chain;
            adaptArgs = lib.id;
          };

        aspect = {
          includes = [
            vimClass
            vimAspect
          ];
        };
      in
      den.lib.aspects.resolve "nvf" aspect;
  };

  perSystem =
    { pkgs, ... }:
    {
      packages.default = den.lib.nvf.package pkgs den.aspects.neovim;
    };

  flake.homeModules.default =
    {
      config,
      pkgs,
      ...
    }:
    let
      cfg = config.dev.nvim;
    in
    {
      key = "dev.nix#homeModules.default";

      options.dev.nvim = mkNvimOptions pkgs "Self-contained nvf Neovim package to install.";

      config = lib.mkIf cfg.enable {
        home.packages = [ cfg.package ];
      };
    };

  flake.nixosModules.default =
    {
      config,
      pkgs,
      ...
    }:
    let
      cfg = config.dev.nvim;
    in
    {
      key = "dev.nix#nixosModules.default";

      options.dev.nvim = mkNvimOptions pkgs "Self-contained nvf Neovim package to install system-wide.";

      config = lib.mkIf cfg.enable {
        environment.systemPackages = [ cfg.package ];
      };
    };

  dev.nvim = {
    description = "Portable nvf Neovim configuration";

    homeManager = {
      imports = [ top.config.flake.homeModules.default ];
      dev.nvim.enable = lib.mkDefault true;
    };

    provides.to-users.homeManager = {
      imports = [ top.config.flake.homeModules.default ];
      dev.nvim.enable = lib.mkDefault true;
    };
  };
}
