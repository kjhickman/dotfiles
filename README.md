# dotfiles

A Nix flake for my macOS and NixOS-WSL machines. nix-darwin and NixOS manage each system, and Home Manager manages my user config on both.

## Layout

- `flake.nix` defines `darwinConfigurations.macos` and `nixosConfigurations.wsl`.
- `darwin/` contains nix-darwin system settings and Homebrew packages.
- `wsl/` contains NixOS-WSL system settings.
- `system/` contains system settings shared by `darwin/` and `wsl/`, including the Home Manager setup.
- `home/` contains the Home Manager config for both machines. `home/default.nix` imports every `home/modules/*.nix` file automatically.
- `home/skills/` contains the agent skills that `home/modules/skills.nix` installs.
- `pkgs/` contains custom package derivations.
- `.githooks/pre-commit` formats staged `.nix` files and checks that both systems still evaluate.

## Rebuild a machine

On macOS, run:

```
sudo darwin-rebuild switch --flake ~/repos/dotfiles#macos
```

On WSL, run:

```
sudo nixos-rebuild switch --flake ~/repos/dotfiles#wsl
```

The fish abbreviation `nsw` expands to the command for the current machine.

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
