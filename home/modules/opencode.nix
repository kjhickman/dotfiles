{
  config,
  lib,
  pkgs,
  ...
}:

let
  browse = pkgs.callPackage ../../pkgs/browse { };
in
{
  home.packages = [ browse ];

  programs.opencode = {
    enable = true;
    context = ''
      # Harness

      - Subagents always run in the background. When a skill says to run them in the foreground or wait for them, spawn them all, end your turn, and combine their results once every one has reported. Never do a subagent's work inline instead.
      - `python3` comes from Nix and its site-packages are read-only, so `pip install` fails. For Python packages, use `uv run --with <pkg>`, `uvx <tool>`, or a uv project.
    ''
    + (
      # The shell tool runs zsh on macOS and bash elsewhere, although the login shell is fish.
      if pkgs.stdenv.hostPlatform.isDarwin then
        ''
          - The shell is zsh, where `''${PIPESTATUS[0]}` is empty. When a command's exit status matters, write its output to a file and read `$?` before trimming it, or use `''${pipestatus[1]}`.
          - zsh doesn't word-split unquoted variables. Pass a list as an array (`args=(a b); cmd "''${args[@]}"`) or split it explicitly with `''${=var}`. `status` is a read-only zsh variable, so name exit-code variables something else, such as `rc`.
          - `stat` is GNU coreutils and `sed` is BSD: use `stat -c` and `sed -i '''`.
        ''
      else
        ''
          - The shell is bash, not zsh or fish. When a command's exit status matters after a pipe, use `''${PIPESTATUS[0]}`.
        ''
    );
    settings = {
      enabled_providers = [
        "openai"
        "github-copilot"
        "opencode-go"
        "google"
        "claude-agent"
      ];
      disabled_providers = [ "opencode" ];

      providers.claude-agent.settings.configDir = [
        "${config.xdg.configHome}/claude"
        "${config.xdg.configHome}/claude-personal"
      ];

      # Unofficial OpenCode port of pstack: https://github.com/martinthommesen/opencode-pstack
      plugins = [
        {
          package = "opencode-pstack@0.1.1";
          options = {
            budget = "large";
            roles =
              let
                fast = "claude-agent/haiku#xhigh";
                workhorse = "claude-agent/opus#xhigh";
                deep = "claude-agent/fable#xhigh";
                alt = "openai/gpt-6.2-sol#xhigh";
              in
              {
                "feature, refactoring" = workhorse;
                "bug-fix" = workhorse;
                "perf-issue" = workhorse;
                "hillclimb" = workhorse;
                "judgment and prose" = deep;
                "hardest tasks" = deep;
                "how explorer" = fast;
                "how explainer" = workhorse;
                "why investigators" = workhorse;
                "why synthesizer" = workhorse;
                "reflect tooling" = fast;
                "reflect judgment, divergent, synthesizer" = workhorse;
                "arena runners" = [
                  workhorse
                  deep
                ];
                "arena cross-judge pool" = [
                  alt
                  workhorse
                ];
                "swarm workers" = fast;
                "architect runners" = [
                  workhorse
                  deep
                ];
                "interrogate reviewers" = [
                  deep
                  workhorse
                ];
              };
          };
        }
      ];

      experimental = {
        subagent_depth = 3;
        todo = true;
      };

      permissions = [
        {
          action = "browse_*";
          resource = "*";
          effect = "ask";
        }
      ];

      agents.build.color = "#b4befe";
      agents.plan.color = "#cba6f7";

      agents.general.permissions = [
        {
          action = "subagent";
          resource = "*";
          effect = "allow";
        }
      ];

      agents.ask = {
        mode = "primary";
        color = "#89b4fa";
        permissions = [
          {
            action = "edit";
            resource = "*";
            effect = "deny";
          }
          {
            action = "browse_*";
            resource = "*";
            effect = "deny";
          }
        ];
        system = ''
          You are in Ask mode. Answer the user's question directly.

          Do not edit files, modify system state, or form an implementation plan unless the user explicitly asks for one.
          Use read-only tools as needed to inspect context, then give the concise answer.
        '';
      };
    };
  };

  xdg.configFile."opencode/opencode.json".force = true;
  xdg.configFile."opencode/cli.json" = {
    force = true;
    text = builtins.toJSON {
      "$schema" = "https://opencode.ai/v2/cli.json";
      theme.name = "catppuccin";
      scroll.acceleration = true;
      diffs.wrap = "word";
      session = {
        sidebar = "auto";
        scrollbar = true;
        thinking = "hide";
      };
      animations = true;
      attention.sound = false;
    };
  };
}
