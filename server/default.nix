{ pkgs, ... }:

{
  imports = [
    ../shared
    ../shared/rust-gc.nix
  ];

  networking.hostName = "ironforge";
  time.timeZone = "America/Chicago";

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Boots under both BIOS and UEFI.
  disko.devices.disk.main = {
    # Samsung 970 EVO Plus 2TB. To install on another disk, see README.md.
    device = "/dev/disk/by-id/nvme-eui.0025385811900312";
    content = {
      type = "gpt";
      partitions = {
        bios = {
          size = "1M";
          type = "EF02";
        };
        boot = {
          size = "512M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
  boot.loader.grub = {
    efiSupport = true;
    efiInstallAsRemovable = true;
    configurationLimit = 5; # /boot only fits about twelve kernels and initrds
  };

  # Reboot after a hang or a kernel panic, because nobody may be home to do it.
  systemd.settings.Manager.RuntimeWatchdogSec = "30s";
  boot.kernel.sysctl."kernel.panic" = 10;

  zramSwap.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # a way in over SSH from outside the house if Rex is down
  services.tailscale.enable = true;

  users.users.kyle = {
    isNormalUser = true;
    extraGroups = [
      "docker"
      "wheel"
    ];
    shell = pkgs.fish;
    linger = true; # the Rex server is a user service, which otherwise stops at logout
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFdODfSvua1/lcgkqpK7MMJTIYRlhHdBtmPp6wRt0YaG"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAjRNm6Y6HYukI30ESEB9m5vnAlS7Zl0z+y34fl/uXYQ" # lordaeron-nixos
    ];
  };

  # lets agents rebuild the system, and kyle has no password on a fresh install
  security.sudo.wheelNeedsPassword = false;

  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  environment.systemPackages = [
    pkgs.gcc # rustc links with `cc`
    pkgs.pkg-config
  ];
  # lets `cargo install` build crates that need OpenSSL
  environment.sessionVariables.PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";

  programs.fish.enable = true;
  programs.fish.shellAbbrs = {
    nsw = "sudo nixos-rebuild switch --flake ~/repos/dotfiles#server";
  };

  # needed for the tools installed outside Nix
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = [
    pkgs.icu # .NET crashes without it
  ];

  system.stateVersion = "27.05";
}
