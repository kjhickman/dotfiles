{ inputs, ... }:

let
  # Mirrors the pstack roles in opencode.nix. invoke_subagent rejects Claude models, so alt is Carbon.
  fast = "Gemini Helium (Medium)";
  workhorse = "Gemini Neon (High)";
  deep = "Gemini Neon (XHigh)";
  alt = "Gemini Carbon (High)";
in
{
  programs.antigravity-cli = {
    enable = true;
    # agy installs and updates itself in ~/.local/bin.
    package = null;
    mutableSettings = true;
    settings = {
      artifactReviewPolicy = "agent-decides";
      runningLightSpeed = "fast";
      showFeedbackSurvey = false;
      toolPermission = "always-proceed";
      verbosity = "low";
    };
  };

  # Mirror of cursor/plugins pstack with an Antigravity adapter.
  home.file.".gemini/config/plugins/pstack".source = inputs.pstack;

  # Only Antigravity's pstack reads this path; Pi, OpenCode, and Claude Code keep their own model settings.
  home.file.".agents/pstack-models.md".text = ''
    # pstack model configuration. One line per role. Delete a line to fall back to the skill default.
    # `inherit-parent` or `auto` as a value: the role runs on the parent chat model (omit the subagent `model` and spawn a general-purpose subagent). Alias entries in a panel list still count toward its fan-out.
    # Every other value is an exact `invoke_subagent` `Model` value, such as `${workhorse}`. Pass it verbatim. This overrides the four-tier rule in docs/harness/antigravity.md.
    # defaults: 3
    # budget: large (xhigh)
    feature, refactoring: ${workhorse}
    bug-fix: ${workhorse}
    perf-issue: ${workhorse}
    hillclimb: ${workhorse}
    judgment and prose: ${deep}
    arena runners: ${workhorse}, ${alt}
    arena cross-judge pool: ${alt}, ${workhorse}
    swarm workers: ${fast}
    interrogate reviewers: ${deep}, ${alt}
  '';
}
