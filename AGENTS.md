# AGENTS.md

This is my personal Nix flake for macOS and NixOS-WSL machines. `README.md` maps the repo and lists the rebuild commands.

## Working Rules

- Make surgical changes; this is a personal dotfiles repo, so avoid broad refactors unless asked.
- Put system settings for one platform in `darwin/` or `wsl/`, and system settings shared by both in `system/`.
- Put all Home Manager config in `home/`. A module for one platform still goes in `home/modules/`, wrapped in `lib.mkIf pkgs.stdenv.hostPlatform.isDarwin` as `ghostty.nix` does.
- When adding a Home Manager module, place it in `home/modules/`; it does not need to be manually added to imports.
- Flake evaluation ignores untracked files, so `git add` a new file before you evaluate or rebuild.
- `.githooks/pre-commit` evaluates both systems, so a commit that breaks either one fails.
