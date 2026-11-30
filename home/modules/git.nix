{ pkgs, config, ... }:

{
  programs.git = {
    enable = true;
    signing.format = "openpgp";
    ignores = [
      ".DS_Store"
      "**/.claude/settings.local.json"
    ];
    settings = {
      user = {
        name = "Kyle Hickman";
        email = "kyle@txhickman.com";
      };
      branch.sort = "-committerdate";
      column.ui = "auto";
      commit.verbose = true;
      core.editor = "edit";
      core.autocrlf = "input";
      core.fileMode = false;
      help.autocorrect = "prompt";
      init.defaultBranch = "main";
      tag.sort = "version:refname";

      alias.backdate = "!f() { GIT_AUTHOR_DATE=\"$(date -d \"$1\")\" GIT_COMMITTER_DATE=\"$(date -d \"$1\")\" git commit -m \"$2\"; }; f";

      diff = {
        algorithm = "histogram";
        colorMoved = "plain";
        external = "difft";
        mnemonicPrefix = true;
        renames = true;
      };

      push = {
        default = "simple";
        autoSetupRemote = true;
        followTags = true;
      };

      fetch = {
        prune = true;
        pruneTags = true;
        all = true;
      };

      rerere = {
        enabled = true;
        autoupdate = true;
      };

      rebase = {
        autoSquash = true;
        autoStash = true;
        updateRefs = true;
      };
    };
  };
}
