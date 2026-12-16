{ inputs, lib, ... }:

let
  # Installed into both ~/.agents/skills and Claude Code's skills directory.
  skills = {
    # Vendored show-me from https://github.com/humanlayer/skills/tree/main/plugins/show-me/skills/show-me
    show-me = ../skills/show-me;
    # Vendored prune-tests from https://github.com/caldoai/skills/tree/main/skills/prune-tests
    prune-tests = ../skills/prune-tests;
    # Vendored untangle-codebase from https://github.com/caldoai/skills/tree/main/skills/untangle-codebase
    untangle-codebase = ../skills/untangle-codebase;
    # Vendored socratic-tutor from https://github.com/janestreet/agent_skills/tree/master/socratic-tutor
    socratic-tutor = ../skills/socratic-tutor;
    # Adapted from https://github.com/mattpocock/skills/tree/main/skills/productivity/grill-me
    # (with skills/productivity/grilling merged in), asking via the question tool.
    grill-me = ../skills/grill-me;
    # Adapted from https://github.com/mattpocock/skills/tree/main/skills/engineering/retro
    retro = ../skills/retro;
    # Adapted from https://github.com/mattpocock/skills/tree/main/skills/engineering/wizard
    wizard = ../skills/wizard;
    ponytail-review = "${inputs.ponytail}/skills/ponytail-review";
    ponytail-audit = "${inputs.ponytail}/skills/ponytail-audit";
  };
in
{
  home.file =
    lib.mapAttrs' (name: source: lib.nameValuePair ".agents/skills/${name}" { inherit source; }) skills
    // {
      ".agents/skills/humanizer/SKILL.md".source = "${inputs.humanizer}/SKILL.md";
      ".agents/skills/humanizer/agents/openai.yaml".source = "${inputs.humanizer}/agents/openai.yaml";
    };

  # humanizer's agents/openai.yaml is Codex-only, so Claude Code gets just its SKILL.md.
  programs.claude-code.skills = skills // {
    humanizer = "${inputs.humanizer}/SKILL.md";
  };
}
