{ config, inputs, ... }:

{
  programs.claude-code = {
    enable = true;
    configDir = "${config.xdg.configHome}/claude";
    mutableSettings = true;

    settings = {
      autoUpdate = false;
    };

    plugins.pstack = "${inputs.cursor-plugins}/harness/pstack/claude-code";
  };
}
