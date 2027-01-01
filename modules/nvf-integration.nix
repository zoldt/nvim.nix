{
  config,
  den,
  inputs,
  lib,
  ...
}:
let
  # Forward the custom `vim` class into the `vim` option of `nvf` so aspects
  # can configure Neovim natively via `vim.*` and resolve through one pipeline.
  vimClass =
    { class, aspect-chain }:
    den.batteries.forward {
      each = lib.singleton class;
      fromClass = _: "vim";
      intoClass = _: "nvf";
      intoPath = _: [ "vim" ];
      fromAspect = _: lib.head aspect-chain;
      adaptArgs = lib.id;
    };

  mkNeovim =
    pkgs:
    (inputs.nvf.lib.neovimConfiguration {
      inherit pkgs;
      modules = [
        (den.lib.aspects.resolve "nvf" den.aspects.neovim)
      ];
    }).neovim;

  installNvim =
    { pkgs, ... }:
    {
      # Reuse the flake's single standalone wrapper so packages.default,
      # devShells.nix, and zen's Home Manager installs share one derivation.
      home.packages = [ config.flake.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    };
in
{
  flake-file.inputs.nvf = {
    url = "github:NotAShelf/nvf";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.classes = {
    nvf.description = "Raw nvf configuration modules passed to nvf.lib.neovimConfiguration";
    vim = {
      description = "nvf vim.* configuration forwarded into the nvf class";
      forwardTo = {
        class = "nvf";
        path = [ "vim" ];
      };
    };
  };

  den.aspects.neovim.includes = [ vimClass ];

  # Support both user/standalone-home scope (top-level homeManager) and host
  # scope targeting hosted users (provides.to-users.homeManager) without HM's
  # programs.neovim wrapper.
  dev.nvim = {
    homeManager = installNvim;
    provides.to-users.homeManager = installNvim;
  };

  perSystem =
    { pkgs, ... }:
    {
      packages.default = mkNeovim pkgs;
    };
}
