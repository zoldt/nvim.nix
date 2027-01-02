# Custom nvf/vim class bridge into nvf.lib.neovimConfiguration, standard
# homeModules.default / nixosModules.default, and thin denful.dev.nvim wrapper.
{
  config,
  den,
  dev,
  inputs,
  lib,
  withSystem,
  ...
}:
let
  topConfig = config;

  # Shared option and package wiring for Home Manager and NixOS standard modules.
  mkNvimOptions =
    { lib, pkgs }:
    {
      enable = lib.mkEnableOption "Trent's portable nvf Neovim configuration";
      package = lib.mkOption {
        type = lib.types.package;
        default = withSystem pkgs.stdenv.hostPlatform.system (
          { config, ... }: config.packages.default
        );
        defaultText = lib.literalExpression "inputs.dev.packages.<system>.default";
        description = "Self-contained nvf Neovim wrapper package to install.";
      };
    };
in
{
  flake-file.inputs.nvf = {
    url = "github:notashelf/nvf";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Den's classSchemaType requires an explicit description on every custom class.
  den.classes = {
    nvf.description = "Standalone nvf Neovim configuration domain";
    vim.description = "Neovim configuration domain forwarded into nvf.vim";
  };

  # Den's nvf-standalone pattern: forward the custom `vim` class into `nvf.vim`
  # and resolve via `den.lib.aspects.resolve` into `nvf.lib.neovimConfiguration`.
  den.lib.nvf = {
    module =
      vimAspect:
      let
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
      in
      den.lib.aspects.resolve "nvf" {
        includes = [
          vimClass
          vimAspect
        ];
      };

    package =
      pkgs: vimAspect:
      (inputs.nvf.lib.neovimConfiguration {
        inherit pkgs;
        modules = [ (den.lib.nvf.module vimAspect) ];
      }).neovim;
  };

  # Internal root aspect composing all nvf sub-aspects into packages.default.
  den.aspects.neovim.includes = [
    dev.languages.nix
  ];

  perSystem =
    { pkgs, ... }:
    {
      packages.default = den.lib.nvf.package pkgs den.aspects.neovim;
    };

  # Single source of truth for Home Manager consumers; keyed so importing both
  # directly and via Den's host/user routing deduplicates cleanly.
  flake.homeModules.default = {
    key = "dev.nix#homeModules.default";
    imports = [
      (
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.dev.nvim;
        in
        {
          options.dev.nvim = mkNvimOptions { inherit lib pkgs; };

          config = lib.mkIf cfg.enable {
            home.packages = [ cfg.package ];
          };
        }
      )
    ];
  };

  # Single source of truth for NixOS consumers (never delegates to programs.neovim).
  flake.nixosModules.default = {
    key = "dev.nix#nixosModules.default";
    imports = [
      (
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.dev.nvim;
        in
        {
          options.dev.nvim = mkNvimOptions { inherit lib pkgs; };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];
          };
        }
      )
    ];
  };

  # Thin Den wrapper around homeModules.default; inclusion activates Neovim for
  # user/standalone home scopes (top-level homeManager) and host scopes (to-users).
  dev.nvim = {
    description = "Install Trent's portable nvf Neovim configuration in Home Manager";
    homeManager = {
      imports = [ topConfig.flake.homeModules.default ];
      dev.nvim.enable = true;
    };
    provides.to-users.homeManager = {
      imports = [ topConfig.flake.homeModules.default ];
      dev.nvim.enable = true;
    };
  };
}
