{ config, pkgs, ... }:

{
  imports = [
    ../system/codex.nix
    ../system/home-manager.nix
    ../system/nix.nix
  ];

  networking.hostName = "lordaeron-nixos";

  wsl.enable = true;
  wsl.defaultUser = "kyle";
  wsl.wslConf.automount.mountFsTab = true;

  fileSystems."/mnt/g" = {
    device = "G:";
    fsType = "drvfs";
    options = [
      "metadata"
      "uid=1000"
      "gid=100"
      "nofail"
      "noauto"
      "x-systemd.automount"
    ];
  };

  environment.systemPackages = [
    pkgs.wget # needed for VSCode remote
    pkgs.gcc
  ];

  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  # rustup points its toolchains at its own store path for the loader and linker, and tools
  # from `cargo install` point at store libraries. Nix can't see either, so without these
  # roots, GC deletes them once an update replaces them.
  systemd.services.nix-gc.preStart =
    let
      inherit (config.home-manager.users.kyle.home.sessionVariables) CARGO_HOME RUSTUP_HOME;
    in
    ''
      roots=/nix/var/nix/gcroots/rust
      rm -rf "$roots"
      mkdir -p "$roots"
      grep -rsahoE '/nix/store/[0-9a-z]{32}-[0-9a-zA-Z+._?=-]+' \
        ${RUSTUP_HOME}/toolchains/*/bin \
        ${RUSTUP_HOME}/toolchains/*/lib/rustlib/*/bin \
        ${CARGO_HOME}/bin |
        sort -u |
        while read -r path; do
          if [ -e "$path" ]; then ln -s "$path" "$roots/"; fi
        done
    '';

  services.dbus.implementation = "dbus";

  programs.fish.enable = true;
  users.users.kyle.shell = pkgs.fish;
  users.users.kyle.extraGroups = [ "docker" ];
  programs.fish.shellAbbrs = {
    nsw = "sudo nixos-rebuild switch --flake ~/repos/dotfiles#wsl";
  };

  # needed for VSCode remote
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    icu
    openssl
    zlib
    curl
    stdenv.cc.cc

    # Needed for Bun/Playwright downloaded Chromium on NixOS/WSL.
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    glib
    gobject-introspection
    libdrm
    libGL
    libgbm
    libxkbcommon
    nspr
    nss
    pango
    pciutils
    systemd
    vulkan-loader
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
  ];

  system.stateVersion = "24.05";
}
