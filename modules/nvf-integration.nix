{
  den,
  lib,
  inputs,
  nvim,
  ...
}:
let
  # Forward the custom `vim` class into `nvf`'s `vim` option so aspects write
  # `vim.<opt>` directly while resolving into `nvf.lib.neovimConfiguration`.
  vimClass =
    { class, aspect-chain }:
    den.batteries.forward {
      each = lib.singleton true;
      fromClass = _: "vim";
      intoClass = _: "nvf";
      intoPath = _: [ "vim" ];
      fromAspect = _: lib.head aspect-chain;
      adaptArgs = lib.id;
    };
in
{
  flake-file.inputs.nvf = {
    url = "github:NotAShelf/nvf";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.classes = {
    nvf.description = "nvf standalone Neovim module";
    vim = {
      description = "nvf vim.* configuration forwarded into nvf.vim";
      forwardTo = {
        class = "nvf";
        path = [ "vim" ];
      };
    };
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
      den.lib.aspects.resolve "nvf" {
        includes = [
          vimClass
          vimAspect
        ];
      };
  };

  # Share the single self-contained Neovim build between `nix run` and `zoldt/zen`
  # instead of going through Home Manager's `programs.neovim`.
  nvim.default.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ (den.lib.nvf.package pkgs nvim.default) ];
    };

  perSystem =
    { pkgs, ... }:
    {
      packages.default = den.lib.nvf.package pkgs nvim.default;
    };
}
