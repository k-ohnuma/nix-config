{ inputs, ... }:
{
  programs.codex = {
    enable = true;
    mutableSettings = true;
    plugins = [ inputs.superpowers ];
  };

  programs.claude-code = {
    enable = true;
    plugins.superpowers = inputs.superpowers;
  };
}
