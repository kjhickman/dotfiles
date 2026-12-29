# dotfiles

A Nix flake for my macOS, NixOS-WSL, and NixOS home server machines. nix-darwin and NixOS manage each system, and Home Manager manages my user config on all of them. Windows doesn't run Nix, so mise sets it up from `windows/`.

## Layout

- `flake.nix` defines `darwinConfigurations.macos`, `nixosConfigurations.wsl`, and `nixosConfigurations.server`.
- `darwin/` contains nix-darwin system settings and Homebrew packages.
- `wsl/` contains NixOS-WSL system settings.
- `server/` contains NixOS system settings for the home server.
- `shared/` contains system settings shared by `darwin/`, `wsl/`, and `server/`, including the Home Manager setup. `rust-gc.nix` is only for `wsl/` and `server/`, which import it directly.
- `home/` contains the Home Manager config for all three machines. `home/default.nix` imports every `home/modules/*.nix` file automatically.
- `home/skills/` contains the agent skills that `home/modules/skills.nix` installs. On Windows, `windows/config.toml` links them into `~/.agents/skills` and `~/.claude/skills`.
- `pkgs/` contains custom package derivations.
- `windows/` contains the Windows config that mise applies. `windows/config.toml` lists the packages to install and the dotfiles to copy, and the folders next to it hold those dotfiles.

## Rebuild a machine

On macOS, run:

```
sudo darwin-rebuild switch --flake ~/repos/dotfiles#macos
```

On WSL, run:

```
sudo nixos-rebuild switch --flake ~/repos/dotfiles#wsl
```

On the home server, run:

```
sudo nixos-rebuild switch --flake ~/repos/dotfiles#server
```

The fish abbreviation `nsw` expands to the command for the current machine.

On Windows, run this to pull the repository and apply it:

```
mise bootstrap --update
```

## Set up a new Mac

1. Install the Xcode command line tools, which include `git`:

   ```
   xcode-select --install
   ```

2. Clone this repository:

   ```
   git clone https://github.com/kjhickman/dotfiles.git ~/repos/dotfiles
   ```

3. Install upstream Nix with the [Determinate Nix Installer](https://github.com/DeterminateSystems/nix-installer). The installer defaults to Determinate Nix, which conflicts with the `nix.*` settings in this flake and makes the first `darwin-rebuild` abort.

   ```
   curl -fsSL https://install.determinate.systems/nix | sh -s -- install --prefer-upstream-nix
   ```

4. Install Rosetta. `darwin/homebrew.nix` turns on `nix-homebrew.enableRosetta`, which sets up a Homebrew prefix for Rosetta 2.

   ```
   softwareupdate --install-rosetta
   ```

5. Run the first rebuild:

   ```
   sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/repos/dotfiles#macos
   ```

6. Open a new shell and [install the tools outside Nix](#install-tools-outside-nix).

## Set up NixOS-WSL

1. Download `nixos.wsl` from the [latest NixOS-WSL release](https://github.com/nix-community/NixOS-WSL/releases/latest). In PowerShell, install it from the download folder and open a shell:

   ```
   wsl --install --from-file nixos.wsl
   wsl -d NixOS
   ```

2. Run the first rebuild straight from GitHub, because `kyle` has no home directory to clone into yet. Use `boot` instead of `switch`: this flake changes the default user from `nixos` to `kyle`, and `switch` can leave the new account misconfigured.

   ```
   sudo nixos-rebuild boot --flake github:kjhickman/dotfiles#wsl
   ```

3. Exit the shell. In PowerShell, start NixOS once as root to apply the user change, then stop it again:

   ```
   wsl -t NixOS
   wsl -d NixOS --user root exit
   wsl -t NixOS
   ```

4. Open NixOS again with `wsl -d NixOS`. You should now be `kyle`. Clone this repository:

   ```
   git clone https://github.com/kjhickman/dotfiles.git ~/repos/dotfiles
   ```

5. [Install the tools outside Nix](#install-tools-outside-nix).

## Set up the home server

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

11. [Install the tools outside Nix](#install-tools-outside-nix).

To update Rex, run `nix flake update rex` and rebuild. A rebuild leaves the running server alone. To move it to the new version, run `systemctl --user restart rex`, which restarts the programs in its sessions.

## Set up Windows

1. Turn on Developer Mode in Settings, which lets mise create symlinks without administrator rights. Search Settings for "developer mode" to find it.

2. In PowerShell, install Scoop, then use it to install mise:

   ```
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   irm get.scoop.sh | iex
   scoop install mise
   ```

3. Clone this repository and apply `windows/`:

   ```
   mise bootstrap --from https://github.com/kjhickman/dotfiles.git --from-dir $HOME\repos\dotfiles --config-dir windows
   ```

   mise clones the repository to `~/repos/dotfiles` and links `~/.config/mise` to `windows/`, so `windows/config.toml` becomes its global config. If Git is missing, mise offers to install it. mise then installs the packages and links the dotfiles into place.

4. Open a new terminal, so that the new PowerShell profile loads.

The dotfiles are symlinks to their sources in `windows/`, so an edit there takes effect without an apply. Windows Terminal's `settings.json` is the exception. Terminal can't save from its settings UI through a symlink, so mise copies that file instead. A change in `windows/terminal/settings.json` reaches Terminal only when you run `mise bootstrap` or `mise dot apply`.

Terminal rewrites `settings.json` when you change a setting in its UI. The next apply prints a warning and overwrites that change. To keep the change, copy it back into the repository before you apply:

```
mise dot add ~/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json
```

Deleting an entry from `[bootstrap.packages]` doesn't uninstall the package. Uninstall it with `scoop uninstall` or `winget uninstall`.

The profile target in `windows/config.toml` assumes that OneDrive backs up `Documents`. Without OneDrive, the target is `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1`.

## Install tools outside Nix

These tools manage their own versions, so install them by hand on each new machine after the first rebuild. Nix also installs Claude Code and OpenCode, but the copies below come first on `PATH`.

### .NET SDKs

Nix installs `dotnetup`, which installs the SDKs:

```
dotnetup install 8 9 10 latest
```

### Rust

Nix installs `rustup`, which installs the toolchain:

```
rustup default stable
```

### Blood

```
curl -fsSL https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.sh | sh
```

The Blood agent skill links into `~/.blood`, so it's broken until you run this.

### Aspire

```
curl -sSL https://aspire.dev/install.sh | bash
aspire certs trust
```

### Claude Code

Log in twice, once for each account. The second account has its own config directory.

```
curl -fsSL https://claude.ai/install.sh | bash
claude auth login
CLAUDE_CONFIG_DIR=~/.config/claude-personal claude auth login
```

### OpenCode

Set up Claude Code first, because the `claude-agent` provider uses both of its logins.

```
bun install -g --trust @opencode/cli
opencode auth login github-copilot
opencode auth login claude-agent
opencode auth login opencode-go
```

### Antigravity CLI

Install `agy`, then run it once to sign in:

```
curl -fsSL https://antigravity.google/cli/install.sh | bash
agy
```
