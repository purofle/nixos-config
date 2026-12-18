{ pkgs, ... }:

let
  drawy = pkgs.drawy.overrideAttrs (
    finalAttrs: oldAttrs: {
      version = "1.1.0";
      src = pkgs.fetchurl {
        url = "mirror://kde/stable/drawy/${finalAttrs.version}/drawy-${finalAttrs.version}.tar.xz";
        hash = "sha256-FMHmUHmpDZ8CTIrHrdFZPWmewdrAbRqJbOu+kGRR46Q=";
      };

      buildInputs = oldAttrs.buildInputs ++ [
        pkgs.kdePackages.ktextaddons
        pkgs.kdePackages.kuserfeedback
        pkgs.kdePackages.sonnet
        pkgs.zstd
      ];

      # The 1.1.0 tarball still reports the development version.
      postPatch = (oldAttrs.postPatch or "") + ''
        substituteInPlace CMakeLists.txt \
          --replace-fail 'set(DRAWY_VERSION "1.0.43")' 'set(DRAWY_VERSION "${finalAttrs.version}")'
      '';
    }
  );
in
{
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    lm_sensors
    s-tui
    gparted
    usbutils
    qemu-user
    nvtopPackages.intel
    pciutils
    sbctl
    qemu
    bubblewrap
    android-tools
    wechat-uos
    osu-lazer-bin
    xmind
    #cisco-packet-tracer_9
    wpsoffice-cn
    feishu
    gnucash
    krita
    drawy
  ];
}
