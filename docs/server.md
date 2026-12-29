# Set up the home server

`server/` configures `ironforge`, an always-on PC at home that runs Rex so that the iPad can connect to it over Tailscale.

1. On the Mac, download the [NixOS minimal ISO for x86_64](https://channels.nixos.org/nixos-unstable/latest-nixos-minimal-x86_64-linux.iso). Plug in a USB stick and find its disk number:

   ```
   diskutil list external
   ```

   Write the ISO to the stick. **This erases the stick.**

   ```
   diskutil unmountDisk /dev/diskN
   sudo /bin/dd if=<iso> of=/dev/rdiskN bs=4m
   ```

2. In the PC's BIOS, turn off Secure Boot and set the PC to power on after a power cut. Connect Ethernet and boot from the stick.

3. On the PC, set a temporary password for the installer and get the PC's IP address:

   ```
   passwd
   ip -brief address
   ```

4. From the Mac, list the PC's disks:

   ```
   ssh nixos@<ip> ls -l /dev/disk/by-id
   ```

   In `server/default.nix`, set `device` to the path of the internal disk. Use the whole disk, not a name ending in `-part1`, and not the USB stick (`usb-...`). If the disk has several names, use the one that shows its model. Commit and push the change, because rebuilds use it too.

5. Install NixOS from the Mac. **This command erases the whole disk on the PC.** `--build-on remote` is there because a Mac can't build x86_64 Linux packages, and `--copy-host-keys` keeps SSH from warning about a changed host key.

   ```
   nix run github:nix-community/nixos-anywhere -- --flake ~/repos/dotfiles#server --build-on remote --copy-host-keys -i ~/.ssh/github_ed25519 --target-host nixos@<ip>
   ```

   Enter the password from step 3 when it asks. Remove the stick when the PC restarts.

6. Log in from the Mac:

   ```
   ssh -i ~/.ssh/github_ed25519 kyle@<ip>
   ```

   Set a password, so that you can log in with a keyboard and monitor if the network is down. SSH still accepts only the key.

   ```
   sudo passwd kyle
   ```

   The PC joins Tailscale as two nodes: `ironforge` is for SSH, and `ironforge-rex` is for Rex. Run each command and open the link that it prints:

   ```
   sudo tailscale up
   rex server status
   ```

   Sign in to both with the same Tailscale account as the iPad. Rex admits only the account that enrolled the node. Rex also needs MagicDNS and HTTPS certificates, so turn on both in the [Tailscale DNS settings](https://login.tailscale.com/admin/dns).

7. In the [Tailscale admin console](https://login.tailscale.com/admin/machines), disable key expiry for `ironforge` and `ironforge-rex`. Otherwise you lose access when the keys expire.

8. On the PC, show a QR code and scan it with Rex on the iPad:

   ```
   rex server tailscale pair
   ```

9. Clone this repository on the PC:

   ```
   git clone https://github.com/kjhickman/dotfiles.git ~/repos/dotfiles
   ```

10. Log in to GitHub. Choose SSH, and let `gh` generate a new key and upload it:

    ```
    gh auth login
    ```

    `gh` names the key `id_ed25519`, but `home/modules/ssh.nix` uses `github_ed25519` for GitHub, so rename it:

    ```
    mv ~/.ssh/id_ed25519 ~/.ssh/github_ed25519
    mv ~/.ssh/id_ed25519.pub ~/.ssh/github_ed25519.pub
    ```

11. [Install the tools outside Nix](tools-outside-nix.md).

To update Rex, run `nix flake update rex` and rebuild. A rebuild leaves the running server alone. To move it to the new version, run `systemctl --user restart rex`, which restarts the programs in its sessions.
