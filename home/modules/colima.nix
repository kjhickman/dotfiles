{
  config,
  lib,
  pkgs,
  ...
}:

lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  # Runs the default profile as a launchd agent at login and makes `colima`
  # the active docker context.
  services.colima = {
    enable = true;
    colimaHomeDir = "${config.xdg.configHome}/colima";
  };

  # The agent only gets DOCKER_CONFIG when programs.docker-cli is enabled, so
  # without this colima would create and activate its context in ~/.docker.
  launchd.agents.colima-default.config.EnvironmentVariables.DOCKER_CONFIG =
    config.home.sessionVariables.DOCKER_CONFIG;

  # launchd won't start the agent if its log file's directory is missing, and
  # colima ignores COLIMA_HOME (falling back to ~/.colima) unless it exists.
  home.activation.createColimaDirs = lib.hm.dag.entryBefore [ "setupLaunchAgents" ] ''
    run mkdir -p \
      ${lib.escapeShellArg (dirOf config.services.colima.profiles.default.logFile)} \
      ${lib.escapeShellArg config.home.sessionVariables.COLIMA_HOME}
  '';
}
