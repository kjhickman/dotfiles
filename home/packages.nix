{ pkgs, lib, ... }:

let
  prmt = pkgs.prmt.overrideAttrs (oldAttrs: {
    checkFlags =
      (oldAttrs.checkFlags or [ ])
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        "--skip=modules::path::tests::relative_path_inside_home_renders_tilde"
        "--skip=modules::path::tests::relative_path_with_shared_prefix_is_not_tilde"
      ];
  });
in
{
  home.packages =
    with pkgs;
    [
      # general
      bat
      coreutils
      eza
      difftastic
      neovim
      nixd
      prmt
      ripgrep
      sqlite
      tldr
      msedit

      # cloud
      awscli2
      cf
      flyctl

      #dev
      bun
      deno
      go
      gh
      just
      k6
      (lua5_1.withPackages (
        luaPackages: with luaPackages; [
          busted
          luabitop
          luacheck
        ]
      ))
      nodejs_24
      ollama
      playwright
      powershell
      rustup
      selene
      stylua
      # terraform
      opentofu
      python3
      typescript
      uv
      zig
      zls
      # misc
      hledger
      hledger-ui
      fastchess
      stockfish
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      (callPackage ../pkgs/cutechess.nix { })
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      xdg-utils
    ];
}
