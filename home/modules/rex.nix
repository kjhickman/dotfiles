{ lib, pkgs, ... }:

lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  xdg.configFile."rex/init.lua".source = ./rex/init.lua;
}
