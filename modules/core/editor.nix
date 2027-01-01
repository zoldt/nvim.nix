{
  dev.core.editor.vim = {
    viAlias = true;
    vimAlias = true;
    lineNumberMode = "relNumber";
    preventJunkFiles = true;
    undoFile.enable = true;
    searchCase = "smart";

    clipboard = {
      enable = true;
      registers = "unnamedplus";
    };

    # Use nvf's vim.opts alias for vim.options because Nix treats top-level
    # `options` inside a deferredModule (Den's vim class) as option defs.
    opts = {
      expandtab = true;
      tabstop = 2;
      shiftwidth = 2;
      softtabstop = 2;
      scrolloff = 8;
      signcolumn = "yes";
      termguicolors = true;
    };

    globals.mapleader = " ";

    lsp = {
      enable = true;
      formatOnSave = true;
    };

    treesitter.enable = true;

    languages = {
      enableFormat = true;
      enableTreesitter = true;
      enableExtraDiagnostics = true;
    };
  };
}
