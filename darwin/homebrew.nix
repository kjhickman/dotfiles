{
  nix-homebrew = {
    enable = true;
    enableRosetta = true;
    user = "kyle";
  };

  # Rebuilds only install and zap; run `brew upgrade` to upgrade.
  # Leave casks with `auto_updates true` (Docker, Chrome, Zoom, ...) to their own updaters.
  environment.variables.HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS = "1";

  homebrew = {
    enable = true;
    onActivation.cleanup = "zap";

    casks = [
      "anomaly-hex"
      "antigravity"
      "battle-net"
      "bitwarden"
      "brave-browser"
      "chatgpt"
      "claude"
      "discord"
      "docker-desktop"
      "font-jetbrains-mono-nerd-font"
      "font-maple-mono"
      "font-monaspace"
      "freac"
      "garmin-express"
      "ghostty"
      "google-chrome"
      "google-drive"
      "grok-bot"
      "grok-build-app"
      "jetbrains-toolbox"
      "mullvad-vpn"
      "obsidian"
      "opencode-desktop"
      "passenger-ide"
      "qbittorrent"
      "rex-app"
      "slack"
      "steam"
      "tailscale-app"
      "visual-studio-code"
      "vorssaint"
      # "vlc"
      "zoom"
    ];
  };
}
