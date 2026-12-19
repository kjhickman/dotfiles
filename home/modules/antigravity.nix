{ inputs, ... }:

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
}
