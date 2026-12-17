{ pkgs, ... }:

{

  imports = [
    ./common/programs/python.nix
    ./common/programs/git.nix
    ./common/programs/1password.nix
  ];

  home.packages = with pkgs; [
    gh
    lazygit
    pre-commit
    pnpm
    nodejs
    rustup
    rustPlatform.bindgenHook
    gcc
    clang-tools
    zulu
    jq
    go
    ripgrep
    kitty
    tmux
    zellij
    jujutsu
    codex
    scrcpy
    android-studio
    chatgpt
    antigravity-cli

  ];

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      forwardAgent = true;
      addKeysToAgent = "no";
      compression = false;
      serverAliveInterval = 0;
      serverAliveCountMax = 3;
      hashKnownHosts = false;
      userKnownHostsFile = "~/.ssh/known_hosts";
      controlMaster = "no";
      controlPath = "~/.ssh/master-%r@%n:%p";
      controlPersist = "no";
    };
  };
}
