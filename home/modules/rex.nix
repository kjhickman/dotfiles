{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:

let
  inherit (osConfig.networking) hostName;
in
{
  imports = [ inputs.rex.homeManagerModules.default ];

  xdg.configFile = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    "rex/init.lua".source = ./rex/init.lua;
  };

  services.rex = lib.mkIf (hostName == "ironforge") {
    enable = true;
    tailscale = {
      enable = true;
      hostname = "${hostName}-rex"; # the system's own Tailscale node uses the plain hostname
    };
  };
}
