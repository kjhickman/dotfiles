{ config, lib, ... }:
let
  home = config.home.homeDirectory;
  configHome = config.xdg.configHome;
  dataHome = config.xdg.dataHome;
  cacheHome = config.xdg.cacheHome;
  tfPluginCache = "${cacheHome}/tofu/plugin-cache";
in
{
  xdg.enable = true;
  programs.zoxide.enable = true;

  home.sessionPath = [
    "${home}/.local/bin"
    "${cacheHome}/.bun/bin"
    "${configHome}/.dotnet/tools"
    "${home}/.dotnet/tools"
    "${dataHome}/cargo/bin"
    "${dataHome}/go/bin"
    "${home}/.aspire/bin"
  ];

  home.sessionVariables = {
    GOPATH = "${dataHome}/go";
    RUSTUP_HOME = "${dataHome}/rustup";
    CARGO_HOME = "${dataHome}/cargo";
    NUGET_PACKAGES = "${cacheHome}/NuGetPackages";
    AWS_CONFIG_FILE = "${configHome}/aws/config";
    AWS_SHARED_CREDENTIALS_FILE = "${configHome}/aws/credentials";
    DOCKER_CONFIG = "${configHome}/docker";
    DOTNET_CLI_HOME = "${configHome}";
    LEDGER_FILE = "${home}/repos/ledger/master.journal";
    # Share provider downloads across tofu/terraform working dirs.
    TF_PLUGIN_CACHE_DIR = tfPluginCache;
  };

  # tofu/terraform ignore the plugin cache unless the directory already exists.
  home.activation.createTfPluginCache = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p ${lib.escapeShellArg tfPluginCache}
  '';
}
