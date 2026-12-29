# dotfiles

A Nix flake for my macOS, NixOS-WSL, and NixOS home server machines, and a mise config for windows.

## Layout

- `darwin/` contains nix-darwin system settings and Homebrew packages
- `wsl/` contains NixOS-WSL system settings
- `server/` contains NixOS system settings for the home server
- `shared/` contains system settings shared by `darwin/`, `wsl/`, and `server/`
- `home/` contains the Home Manager config for all three machines
- `pkgs/` contains custom package derivations.
- `windows/` contains the Windows config that mise applies

## Rebuild a machine

Three profiles: macos, wsl, and server. For each run:

```
sudo darwin-rebuild switch --flake ~/repos/dotfiles#{profile}
```

The fish abbreviation `nsw` expands to the command for the current machine.

On Windows, run this to pull the repository and apply it:

```
mise bootstrap --update
```
