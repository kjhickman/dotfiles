{ config, inputs, ... }:

{
  programs.claude-code = {
    enable = true;
    configDir = "${config.xdg.configHome}/claude";
    mutableSettings = true;

    settings = {
      autoUpdate = false;
      # Object form instead of `false` so older bundled versions (e.g. Desktop) still parse it.
      attribution = {
        commit = "";
        pr = "";
        sessionUrl = false;
      };
    };

    context = ''
      Never add AI or Claude attribution to anything you write for me: no Co-Authored-By trailers, no "Generated with Claude Code" lines, no session links in commits, PRs, issues, comments, or docs.
    '';

    plugins.pstack = "${inputs.cursor-plugins}/harness/pstack/claude-code";
  };
}
