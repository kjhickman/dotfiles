{ config, ... }:

{
  # rustup points its toolchains at its own store path for the loader and linker, and tools
  # from `cargo install` point at store libraries. Nix can't see either, so without these
  # roots, GC deletes them once an update replaces them.
  systemd.services.nix-gc.preStart =
    let
      inherit (config.home-manager.users.kyle.home.sessionVariables) CARGO_HOME RUSTUP_HOME;
    in
    ''
      roots=/nix/var/nix/gcroots/rust
      rm -rf "$roots"
      mkdir -p "$roots"
      grep -rsahoE '/nix/store/[0-9a-z]{32}-[0-9a-zA-Z+._?=-]+' \
        ${RUSTUP_HOME}/toolchains/*/bin \
        ${RUSTUP_HOME}/toolchains/*/lib/rustlib/*/bin \
        ${CARGO_HOME}/bin |
        sort -u |
        while read -r path; do
          if [ -e "$path" ]; then ln -s "$path" "$roots/"; fi
        done
    '';
}
