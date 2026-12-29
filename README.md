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
- `windows/` contains the Windows config that mise applies. `windows/config.toml` lists the packages to install, the dotfiles to link, and the dev tools mise installs, and the folders next to it hold those dotfiles.
- `docs/` contains the guides to set up [a Mac](docs/macos.md), [NixOS-WSL](docs/wsl.md), [the home server](docs/server.md), and [Windows](docs/windows.md), and to [install the tools outside Nix](docs/tools-outside-nix.md).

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
