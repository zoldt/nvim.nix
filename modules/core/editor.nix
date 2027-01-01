{ nvim, ... }:
{
  nvim.default.includes = [ nvim.core ];

  nvim.core.vim = {
    viAlias = true;
    vimAlias = true;

    # Den uses deferredModule evaluation, so nvf aliases `vim.options` to `vim.opts`
    # to avoid colliding with Nix module system `options`.
    opts = {
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      wrap = false;
    };

    globals = {
      mapleader = " ";
      maplocalleader = " ";
    };

    lineNumberMode = "relNumber";
    searchCase = "smart";
    preventJunkFiles = true;
    undoFile.enable = true;

    clipboard = {
      enable = true;
      registers = "unnamedplus";
    };

    # Enable global LSP and language feature toggles so per-language aspects
    # activate LSP, formatting, treesitter, and extra diagnostics cleanly.
    lsp = {
      enable = true;
      formatOnSave = true;
    };

    languages = {
      enableFormat = true;
      enableTreesitter = true;
      enableExtraDiagnostics = true;
    };
  };
}
