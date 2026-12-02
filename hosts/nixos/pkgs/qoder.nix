{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  autoPatchelfHook,
  dpkg,
  makeShellWrapper,
  patchelf,
  wrapGAppsHook3,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libnotify,
  libsecret,
  libuuid,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemdLibs,
  xdg-utils,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  vips,
  commandLineArgs ? "",
}:

let
  # Qoder's prebuilt sharp is linked against libvips 8.17.3, which is ABI
  # incompatible with the 8.18 in nixpkgs. The bundled copy also statically
  # embeds glib and exports its GObject symbols, which clash with the glib
  # Electron loads globally, so build 8.17.3 against the shared glib instead.
  libvips = vips.overrideAttrs (old: {
    version = "8.17.3";
    src = fetchFromGitHub {
      owner = "libvips";
      repo = "libvips";
      tag = "v8.17.3";
      hash = "sha256-yxjfkb2R3JPHbz0vCG4hkW9Davoc9MUPHL9Cqc+Ik0Y=";
      postFetch = ''
        rm -r $out/test/test-suite/images/
      '';
    };
    postPatch = (old.postPatch or "") + ''
      # glib 2.90's g_free is a macro without outer parentheses, so the
      # `(void) F((S))` in VIPS_FREEF no longer parses.
      substituteInPlace libvips/include/vips/memory.h \
        --replace-fail "(void) F((S));" "(void) (F((S)));"
    '';
  });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "qoder";
  version = "0.6.1";

  src = fetchurl {
    url = "https://download.qoder.com/qoder-app/releases/${finalAttrs.version}/Qoder-linux-amd64.deb";
    hash = "sha256-xql0dzhoEMps9fzLC8HoB8OysxeVibi5F1FDxjheeAc=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    makeShellWrapper
    patchelf
    wrapGAppsHook3
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libdrm
    libgbm
    libnotify
    libsecret
    libuuid
    libvips
    libxkbcommon
    nspr
    nss
    pango
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxscrnsaver
    libxshmfence
    libxtst
  ];

  # dlopen()ed by Electron at runtime.
  runtimeDependencies = map lib.getLib [ systemdLibs ];

  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/opt
    cp -r opt/Qoder $out/opt/qoder
    cp -r usr/share $out/share

    # Only the glibc builds of the native node modules are usable.
    rm -r $out/opt/qoder/resources/app.asar.unpacked/node_modules/@img/sharp-linuxmusl-x64 \
      $out/opt/qoder/resources/app.asar.unpacked/node_modules/@img/sharp-libvips-linuxmusl-x64 \
      $out/opt/qoder/resources/app.asar.unpacked/node_modules/@napi-rs/canvas-linux-x64-musl
    # The setuid sandbox helper cannot work from the Nix store; user namespaces are used instead.
    rm $out/opt/qoder/chrome-sandbox

    # Drop the bundled static-glib libvips and link sharp against the shared one.
    sharp_libvips=$out/opt/qoder/resources/app.asar.unpacked/node_modules/@img/sharp-libvips-linux-x64/lib
    rm "$sharp_libvips/libvips-cpp.so.8.17.3"
    patchelf --replace-needed libvips-cpp.so.8.17.3 libvips-cpp.so.42 \
      $out/opt/qoder/resources/app.asar.unpacked/node_modules/@img/sharp-linux-x64/lib/sharp-linux-x64.node

    substituteInPlace $out/share/applications/qoder.desktop \
      --replace-fail "Exec=/opt/Qoder/qoder" "Exec=qoder"

    runHook postInstall
  '';

  postFixup = ''
    makeShellWrapper $out/opt/qoder/qoder $out/bin/qoder \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libGL
          libnotify
          libsecret
        ]
      }" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags ${lib.escapeShellArg commandLineArgs}
  '';

  meta = {
    description = "Agent workbench for human and AI software teams";
    homepage = "https://qoder.com";
    license = lib.licenses.unfree;
    mainProgram = "qoder";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
