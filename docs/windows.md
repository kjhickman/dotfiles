# Set up Windows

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

   mise clones the repository to `~/repos/dotfiles` and links `~/.config/mise` to `windows/`, so `windows/config.toml` becomes its global config. If Git is missing, mise offers to install it. mise then installs the packages, links the dotfiles into place, and installs the tools in `[tools]`. Last, it adds its shims directory to your user `Path`, so programs that don't load the PowerShell profile, such as editors and Git Bash, find those tools too.

4. Open a new terminal, so that the new PowerShell profile and `Path` load.

## Change the config after setup

The dotfiles are symlinks into this repository, so an edit to a source file takes effect without an apply. Windows Terminal's `settings.json` is the exception. Terminal can't save from its settings UI through a symlink, so mise copies that file instead. A change in `windows/terminal/settings.json` reaches Terminal only when you run `mise bootstrap` or `mise dot apply`.

Terminal rewrites `settings.json` when you change a setting in its UI. The next apply prints a warning and overwrites that change. To keep the change, copy it back into the repository before you apply:

```
mise dot add ~/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json
```

Deleting an entry from `[bootstrap.packages]` doesn't uninstall the package. Uninstall it with `scoop uninstall` or `winget uninstall`.

`~/.gitconfig` is a symlink to `windows/git/config`, so `git config --global` writes into the repository. Commit those changes, or revert them if a tool added a setting you don't want.

`mise use -g <tool>` adds a tool to `[tools]` in `windows/config.toml`, through the `~/.config/mise` link. `mise upgrade` moves each tool to the newest release its entry allows. mise waits 24 hours after a release before it picks it for `latest`, so a release from today isn't installed until tomorrow.

The profile target in `windows/config.toml` assumes that OneDrive backs up `Documents`. Without OneDrive, the target is `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1`.
