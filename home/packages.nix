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

  # nixd 2.9.4 doesn't compile against LLVM 23. Remove once nixpkgs includes
  # https://github.com/NixOS/nixpkgs/pull/606829; evaluation fails here when it does.
  nixd = pkgs.nixd.override { llvmPackages = pkgs.llvmPackages_21; };

  # TestVersionWithoutHostname starts its own macOS sandbox, which fails inside a Nix build
  # even with `sandbox = false`. Go only honors the last -skip, so repeat the nixpkgs one.
  flyctl = pkgs.flyctl.overrideAttrs (
    lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      checkFlags = [ "-skip=TestSetupGitHubActionsToken|TestVersionWithoutHostname" ];
    }
  );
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
      jq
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
