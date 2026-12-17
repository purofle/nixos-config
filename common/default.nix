{ pkgs, ... }:

{
  imports = [
    ./fonts.nix
    ./packages.nix
  ];
  nix = {
    settings = {
      substituters = [
        "https://mirrors.ustc.edu.cn/nix-channels/store"
        "https://cache.nixos.org"
      ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "purofle"
        "root"
      ];
      auto-optimise-store = true;
    };
    gc.automatic = false;
  };

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep 2";
    }
    // (
      if pkgs.stdenv.hostPlatform.isDarwin then
        {
          interval = {
            Hour = 0;
            Minute = 0;
          };
        }
      else
        {
          dates = "daily";
        }
    );
  };

  nixpkgs.config.allowUnfree = true;
  time.timeZone = "Asia/Shanghai";
}
