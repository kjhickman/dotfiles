{
  config,
  lib,
  pkgs,
  ...
}:

let
  bloodHome = "${config.home.homeDirectory}/.blood";
  # Ships with each toolchain, so it always matches the installed version.
  skill = config.lib.file.mkOutOfStoreSymlink "${bloodHome}/default/share/skill";
  llvm = pkgs.llvmPackages_23;
in
{
  # Blood manages its own toolchains in ~/.blood, like rustup. Install once per machine with
  # tools/install/install.sh from https://github.com/anomalyco/blood.
  home.sessionPath = [ "${bloodHome}/bin" ];

  home.file.".agents/skills/blood".source = skill;
  home.file."${config.programs.claude-code.configDir}/skills/blood".source = skill;

  # macOS uses the Xcode Command Line Tools instead.
  home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    llvm.lld # GNU ld can't link Blood's tests
  ];
  home.sessionVariables = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    # Not in home.packages because its `cc` would shadow gcc's.
    BLOOD_CC = "${llvm.clang}/bin/clang";
  };
}
