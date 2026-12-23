{ pkgs, ... }:

let
  nvtop4 = pkgs.nvtop.overrideAttrs (finalAttrs: _: {
    version = "4.0.0";
    src = pkgs.fetchFromGitHub {
      owner = "Syllo";
      repo = "nvtop";
      tag = finalAttrs.version;
      hash = "sha256-koqEtzkB5D12q9q856atvtljEvLE47eAT+2Eq+fRdzQ=";
    };
    # Drop the 3.4.0 Darwin test patch.
    patches = [ ];
    # Keep fortified readlink from bypassing the Intel test mock.
    postPatch = ''
      sed -i '1i#ifdef readlink\n#undef _FORTIFY_SOURCE\n#endif' src/extract_gpuinfo_intel_xe.c
    '';
    # GPU tests load libdrm dynamically before postFixup sets the runpath.
    preCheck = ''
      export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath [ pkgs.libdrm ]}
    '';
  });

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
    nvtop4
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
