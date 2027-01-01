{ dev, ... }:
{
  # Stub dev.schema.conf as { } so consumer flakes like zen can import it into
  # den.schema.conf immediately without defensive existence checks.
  dev.schema.conf = { };

  # Compose the standalone Neovim configuration from modular dev.* aspects.
  den.aspects.neovim.includes = [
    dev.core.editor
    dev.languages.nix
  ];
}
