# Set up a new Mac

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

6. Open a new shell and [install the tools outside Nix](tools-outside-nix.md).
