{ pkgs, ... }:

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
      - The shell is zsh, where `''${PIPESTATUS[0]}` is empty. When a command's exit status matters, write its output to a file and read `$?` before trimming it, or use `''${pipestatus[1]}`.
    '';
    settings = {
      enabled_providers = [
        "openai"
        "github-copilot"
        "opencode-go"
        "google"
        "claude-agent"
      ];
      disabled_providers = [ "opencode" ];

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
                alt = "github-copilot/gemini-4-neon#xhigh";
              in
              {
                "feature, refactoring" = workhorse;
                "bug-fix" = workhorse;
                "perf-issue" = workhorse;
                "hillclimb" = workhorse;
                "judgment and prose" = workhorse;
                "hardest tasks" = deep;
                "how explorer" = fast;
                "how explainer" = workhorse;
                "why investigators" = workhorse;
                "why synthesizer" = workhorse;
                "reflect tooling" = fast;
                "reflect judgment, divergent, synthesizer" = workhorse;
                "arena runners" = [
                  workhorse
                  alt
                ];
                "arena cross-judge pool" = [
                  alt
                  workhorse
                ];
                "swarm workers" = fast;
                "architect runners" = [
                  workhorse
                  alt
                ];
                "interrogate reviewers" = [
                  deep
                  alt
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
