{ lib, pkgs, ... }:

lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  # Spotlight ignores symlinked app bundles.
  targets.darwin = {
    linkApps.enable = false;
    copyApps.enable = true;
  };
}
