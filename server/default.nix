{ pkgs, ... }:

{
  imports = [
    ../system/codex.nix
    ../system/home-manager.nix
    ../system/nix.nix
  ];

  networking.hostName = "ironforge";

  # Both CPU vendors are on so that this works on any PC without a generated hardware config.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.cpu.intel.updateMicrocode = true;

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
  };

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
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    linger = true; # the Rex server is a user service, which otherwise stops at logout
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFdODfSvua1/lcgkqpK7MMJTIYRlhHdBtmPp6wRt0YaG"
    ];
  };

  # kyle starts with no password, only an SSH key.
  security.sudo.wheelNeedsPassword = false;

  programs.fish.enable = true;
  programs.fish.shellAbbrs = {
    nsw = "sudo nixos-rebuild switch --flake ~/repos/dotfiles#server";
  };

  # needed for the tools installed outside Nix
  programs.nix-ld.enable = true;

  system.stateVersion = "27.05";
}
