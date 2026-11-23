{ inputs, ... }:

{
  nix-homebrew = {
    enable = true;
    enableRosetta = true;
    user = "kyle";
  };

  homebrew = {
    enable = true;
    onActivation = {
      cleanup = "zap";
      autoUpdate = true;
      upgrade = true;
    };

    casks = [
      "anomaly-hex"
      "antigravity"
      "battle-net"
      "brave-browser"
      "chatgpt"
      "cursor"
      "discord"
      "docker-desktop"
      "font-jetbrains-mono-nerd-font"
      "font-monaspace"
      "freac"
      "garmin-express"
      "ghostty"
      "google-chrome"
      "google-drive"
      "jetbrains-toolbox"
      "mullvad-vpn"
      "obsidian"
      "opencode-desktop"
      "qbittorrent"
      "slack"
      "steam"
      "visual-studio-code"
      "vorssaint"
      # "vlc"
      "zoom"
    ];
  };
}
