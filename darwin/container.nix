{ pkgs, ... }:

# Apple's `container` runtime: Linux containers in lightweight VMs (macOS 26+).
#
# `container system start` registers its apiserver with launchd for the current
# session only, so this agent runs it at login. The plist embeds the package's
# store path, so nix-darwin reloads the agent whenever the package changes; the
# `stop` first makes that reload restart the apiserver on the new version, which
# upstream requires after an upgrade.
let
  container = "${pkgs.container}/bin/container";
in
{
  environment.systemPackages = [ pkgs.container ];

  launchd.user.agents.container.serviceConfig = {
    ProgramArguments = [
      "/bin/sh"
      "-c"
      "${container} system stop; exec ${container} system start --enable-kernel-install"
    ];
    RunAtLoad = true;
    StandardOutPath = "/Users/kyle/Library/Logs/container-system.log";
    StandardErrorPath = "/Users/kyle/Library/Logs/container-system.log";
  };
}
