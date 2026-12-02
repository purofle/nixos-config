{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeShellWrapper,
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
  commandLineArgs ? "",
}:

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
