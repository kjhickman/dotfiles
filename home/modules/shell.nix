let
  abbrs = {
    # Git
    gs = "git status";
    ga = "git add";
    gc = "git commit -m";
    gp = "git push";
    gl = "git log --graph --decorate";
    gco = "git switch";
    gcob = "git switch -c";
    gca = "git commit --amend";
    gac = "git add -A && git commit -m";
    gsave = "git add -A && git commit -m 'wip'";
    gundo = "git reset HEAD~1 --mixed";

    tf = "tofu";
    oc = "opencode";
    ocn = "opencode-native";
    agy = "agy --dangerously-skip-permissions";
  };
in
{
  home.shellAliases = {
    cat = "bat";
    ls = "eza";
    cp = "cp -i";
    mv = "mv -i";
    rm = "rm -I";
  };

  programs.fish.shellAbbrs = abbrs;
  programs.zsh.shellAliases = abbrs;
}
