# AGENTS.md

This is my personal Nix flake for macOS, NixOS-WSL, and NixOS home server machines, plus a mise config for Windows. `README.md` maps the repo and lists the rebuild commands.

## Working Rules

- Make surgical changes; this is a personal dotfiles repo, so avoid broad refactors unless asked.
- Put system settings for one platform in `darwin/`, `wsl/`, or `server/`, and system settings shared by all three in `shared/`. `shared/default.nix` imports those; a module for only the NixOS machines, like `rust-gc.nix`, also goes in `shared/`, but `wsl/` and `server/` import it directly.
- Put all Home Manager config in `home/`. A module for one platform still goes in `home/modules/`, wrapped in `lib.mkIf pkgs.stdenv.hostPlatform.isDarwin` as `ghostty.nix` does.
- Put Windows settings in `windows/`, which mise applies instead of Nix. Its files are copies, not imports of `home/`, so a change in `home/` doesn't reach Windows.
- When adding a Home Manager module, place it in `home/modules/`; it does not need to be manually added to imports.
- Flake evaluation ignores untracked files, so `git add` a new file before you evaluate or rebuild.

## Checks

After changing any `.nix` file or `flake.lock`, format the repo and check that all three systems still evaluate. Nothing runs these for you on commit.

```
nix fmt
nix eval --raw '.#darwinConfigurations.macos.system.drvPath'
nix eval --raw '.#nixosConfigurations.wsl.config.system.build.toplevel.drvPath'
nix eval --raw '.#nixosConfigurations.server.config.system.build.toplevel.drvPath'
```

After changing a file in `windows/`, preview the change on Windows:

```
mise bootstrap --dry-run
```
