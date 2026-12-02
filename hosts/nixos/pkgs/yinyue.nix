{
  lib,
  stdenv,
  requireFile,
  autoPatchelfHook,
  wrapGAppsHook3,
  at-spi2-core,
  cairo,
  ffmpeg,
  fontconfig,
  gdk-pixbuf,
  glib,
  glib-networking,
  gst_all_1,
  gtk3,
  harfbuzz,
  jre_headless,
  libepoxy,
  libglvnd,
  libsecret,
  libx11,
  libxi,
  mpv-unwrapped,
  pango,
  wayland,
  xdg-utils,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yinyue";
  version = "1.8.0+80";

  src = requireFile {
    name = "YinYue-${finalAttrs.version}-linux-x64.tar.gz";
    hash = "sha256-wjqglvVQJQaiMP9M1s3nm5SJg4ttoh5zdBmx683vg5E=";
    message = ''
      Add the local YinYue archive to the Nix store:
        nix-store --add-fixed sha256 /path/to/YinYue-${finalAttrs.version}-linux-x64.tar.gz
    '';
  };

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    at-spi2-core
    cairo
    fontconfig
    gdk-pixbuf
    glib
    glib-networking
    gtk3
    harfbuzz
    jre_headless
    libepoxy
    libx11
    libxi
    pango
    stdenv.cc.cc.lib
    wayland
    zlib
  ]
  ++ (with gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-libav
  ]);

  dontUnpack = true;
  dontStrip = true;
  dontWrapGApps = true;

  # Dart loads the bundled FFI libraries, libmpv and libsecret at runtime.
  appendRunpaths = [
    "${placeholder "out"}/libexec/yinyue/lib"
    "${lib.getLib mpv-unwrapped}/lib"
    "${lib.getLib libsecret}/lib"
  ];

  installPhase = ''
    runHook preInstall

    app="$out/libexec/yinyue"
    install -d "$app" "$out/bin" "$out/share/applications"
    tar -xf "$src" -C "$app"
    substitute "$app/data/plus.baka.musicdl.desktop" \
      "$out/share/applications/plus.baka.musicdl.desktop" \
      --replace-fail "Icon=app_icon" "Icon=plus.baka.musicdl"
    install -Dm644 "$app/data/app_icon.png" \
      "$out/share/icons/hicolor/256x256/apps/plus.baka.musicdl.png"

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath "${jre_headless.home}/lib/server"
  '';

  postFixup = ''
    app="$out/libexec/yinyue"
    makeWrapper "$app/music_downloader" "$out/bin/music_downloader" \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${
        lib.makeBinPath [
          ffmpeg
          xdg-utils
        ]
      }" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libglvnd ]}"
  '';

  meta = {
    description = "YinYue desktop music player";
    license = lib.licenses.unfree;
    mainProgram = "music_downloader";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
