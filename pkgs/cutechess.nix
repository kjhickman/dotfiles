{
  lib,
  cutechess,
  writeText,
}:

# nixpkgs only builds Cute Chess for Linux and Windows, and upstream ships no
# macOS release. The source builds cleanly on darwin; this adds the platform and
# moves the GUI into an app bundle so it launches from Finder with its icon.
let
  infoPlist = writeText "Info.plist" (
    lib.generators.toPlist { escape = true; } {
      CFBundleDevelopmentRegion = "en";
      CFBundleDisplayName = "Cute Chess";
      CFBundleExecutable = "cutechess";
      CFBundleIconFile = "cutechess.icns";
      CFBundleIdentifier = "com.cutechess.cutechess";
      CFBundleInfoDictionaryVersion = "6.0";
      CFBundleName = "Cute Chess";
      CFBundlePackageType = "APPL";
      CFBundleShortVersionString = cutechess.version;
      CFBundleVersion = cutechess.version;
      NSHighResolutionCapable = true;
      NSPrincipalClass = "NSApplication";
    }
  );
in
cutechess.overrideAttrs (old: {
  # The Qt wrapper hook wraps executables under $out/Applications too, so the
  # real binary must already be in the bundle when fixup runs.
  postInstall = (old.postInstall or "") + ''
    app="$out/Applications/Cute Chess.app/Contents"
    install -Dm644 ${infoPlist} "$app/Info.plist"
    install -Dm644 ../projects/gui/res/icons/cutechess_mac.icns "$app/Resources/cutechess.icns"
    mkdir -p "$app/MacOS"
    mv "$out/bin/cutechess" "$app/MacOS/cutechess"
  '';

  # Link after fixup: the wrapper hook would otherwise wrap this symlink a second time.
  postFixup = (old.postFixup or "") + ''
    ln -s "$out/Applications/Cute Chess.app/Contents/MacOS/cutechess" "$out/bin/cutechess"
  '';

  meta = old.meta // {
    platforms = old.meta.platforms ++ lib.platforms.darwin;
  };
})
