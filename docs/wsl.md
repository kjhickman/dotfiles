# Set up NixOS-WSL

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

5. [Install the tools outside Nix](tools-outside-nix.md).
