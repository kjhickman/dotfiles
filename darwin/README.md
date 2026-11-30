# MacOS Info

### Steps required for fresh MacOS install

#### Clone repository
```
git clone https://github.com/kjhickman/dotfiles.git ~/repos/dotfiles
```

#### Install nix
https://github.com/DeterminateSystems/nix-installer

#### Install Rosetta
```
softwareupdate --install-rosetta
```

#### Install XCode
```
xcode-select --install
```

#### First Rebuild
```
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/repos/dotfiles#macos
```
