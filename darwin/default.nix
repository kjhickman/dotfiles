{ inputs, ... }:

{
  imports = [
    ../system/codex.nix
    ../system/nix.nix
    ./container.nix
    ./homebrew.nix
  ];

  networking.hostName = "dalaran";
  networking.computerName = "Kyle's MacBook Pro";
  system.defaults.smb.NetBIOSName = "dalaran";
  system.primaryUser = "kyle";

  # Darwin-specific abbreviations
  programs.fish.shellAbbrs = {
    nsw = "sudo darwin-rebuild switch --flake ~/repos/dotfiles#macos";
  };
  programs.zsh.enable = true;
  programs.fish.enable = true;

  # System defaults
  system.defaults = {
    dock.autohide = true;
    dock.autohide-time-modifier = 0.0;
    dock.autohide-delay = 0.0;
    dock.orientation = "bottom";
    dock.persistent-apps = [
      "/Applications/Google Chrome.app"
      "/Applications/Obsidian.app"
      "/Applications/Rex.app"
    ];
    dock.show-recents = false;
    finder.FXPreferredViewStyle = "clmv";
    loginwindow.GuestEnabled = false;
    NSGlobalDomain.ApplePressAndHoldEnabled = false;
    NSGlobalDomain.InitialKeyRepeat = 15;
    NSGlobalDomain.KeyRepeat = 1;
    NSGlobalDomain."com.apple.keyboard.fnState" = true;
    CustomUserPreferences."com.superlogical.rex"."Workspace.terminalFontName" = "Monaspace Neon";
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  # Copy Nix-installed apps into ~/Applications/Home Manager Apps instead of
  # symlinking them; Spotlight and Launchpad ignore symlinked app bundles.
  home-manager.users.kyle.targets.darwin = {
    linkApps.enable = false;
    copyApps.enable = true;
  };

  # The default Sunday 03:15 slot is missed while the laptop sleeps, and
  # frequent rebuilds reschedule it, so GC never ran. Run daily at midday.
  nix.gc.interval = [
    {
      Hour = 12;
      Minute = 0;
    }
  ];
  nix.optimise.interval = [
    {
      Hour = 12;
      Minute = 30;
    }
  ];

  # System metadata
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  system.stateVersion = 5;
}
