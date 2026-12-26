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

## Set up NixOS-WSL

Install NixOS-WSL with the [NixOS-WSL documentation](https://nix-community.github.io/NixOS-WSL/). Then clone this repository to `~/repos/dotfiles` and run the WSL rebuild command.
