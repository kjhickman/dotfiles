{
  lib,
  osConfig,
  pkgs,
  ...
}:

# Only on ironforge for now. The binary cache has no macOS build of ttt.
lib.mkIf (osConfig.networking.hostName == "ironforge") {
  home.packages = [ pkgs.ttt ];

  # ttt writes its own settings.json, so pick the theme in Options > Theme.
  xdg.configFile."ttt/themes/catppuccin-mocha.json".source = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/eugenioenko/ttt-plugins/4d9688d0300d50a45de9829aa2518b719be13aed/theme-catppuccin-mocha/themes/catppuccin-mocha.json";
    hash = "sha256-4wFENZ+GhmBN7fdfrR0T2aoxuA+U0ddTjHxQoGwcrCM=";
  };
}
