{
  inputs,
  config,
  pkgs,
  # pkgs-softmaker,
  ...
}:

{
  imports = [
    ./modules/zsh.nix
    inputs.zen-browser.homeModules.twilight
    inputs.vicinae.homeManagerModules.default
    inputs.sops-nix.homeManagerModules.sops
    inputs.hermes-agent.homeManagerModules.default
    inputs.zalo-for-linux.homeModules.default
  ];

  # duh
  programs.home-manager.enable = true;

  # Zen Browser
  programs.zen-browser.enable = true;
  programs.zen-browser.nativeMessagingHosts = [ pkgs.firefoxpwa ];

  fonts.fontconfig.enable = true;

  home.username = "veryloooong";
  home.homeDirectory = "/home/veryloooong";
  home.sessionPath = [
    "$HOME/.local/bin"
  ];
  home.packages = with pkgs; [
    # shell
    hexyl
    android-tools # adb and others
    ffmpeg
    dust
    devenv
    unrar

    # productivity
    anki
    vscode-runner
    zed-editor-fhs
    kdePackages.kolourpaint
    xournalpp
    kdePackages.kdenlive
    obsidian
    kdePackages.krecorder
    officecli
    antigravity-cli
    (callPackage ./custom/antigravity-app.nix { }) # Antigravity desktop app
    opencode
    codex
    telegram-desktop

    # browsers
    tor-browser

    # remote
    kdePackages.krdc
    (callPackage ./custom/linuxviewer.nix { })

    # language servers
    nixd
    clang-tools
    pyright

    # formatters
    nixfmt
    ruff

    # runtimes
    uv
    lua
    luarocks
    openjdk
    fnm
    bun

    # Research software
    # zotero

    # debugging
    lldb # for rust
    gdb # for c++

    # entertainment
    qbittorrent
    vesktop
    vlc
    (callPackage ./custom/limusic.nix { })

    # wine
    inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.wine-ge
  ];

  # Zalo (upstream flake packaging, ZaDark variant)
  programs.zalo.enable = true;

  # Hermes dashboard: reachable on LAN + tailnet (host 0.0.0.0). Any
  # non-loopback bind engages the dashboard auth gate — credentials come from
  # the HERMES_DASHBOARD_BASIC_AUTH_* entries in the hermes-env template
  # (values live in secrets/secrets.yaml).
  services.hermes-agent.backend = {
    host = "0.0.0.0";
    mode = "dashboard";
    port = 9119;
  };

  # === DEVELOPMENT ===

  # Git and GitHub
  programs.git = {
    enable = true;
    settings = {
      user = {
        email = "hailong2004ptcnn@gmail.com";
        name = "Hải Long";
      };
      init.defaultBranch = "main";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  programs.delta = {
    enable = true;
    options = {
      side-by-side = true;
      line-numbers = true;
      dark = true;
      syntax-theme = "OneHalfDark";
    };
    enableGitIntegration = true;
  };

  # VSCode
  programs.vscode = {
    enable = true;
    package = pkgs.vscode.fhs;
  };

  # other dotfiles
  home.file = {
    ".config/rustfmt/rustfmt.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/config/rustfmt/rustfmt.toml";
    ".config/zellij/config.kdl".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/config/zellij/config.kdl";
    ".config/helix/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/config/helix/config.toml";
  };

  # === GAMING ===
  programs.lutris = {
    enable = true;
    extraPackages = with pkgs; [
      gamescope
      gamemode
      mangohud
    ];
  };

  # obs
  programs.obs-studio = {
    enable = true;
    plugins = [
      pkgs.obs-studio-plugins.obs-vkcapture
    ];
  };

  # === CUSTOMISATION ===

  # eza = ls replacement
  programs.eza = {
    enable = true;
    colors = "always";
    icons = "auto";
    git = true;
    enableZshIntegration = true;
  };

  # bat = cat replacement
  programs.bat = {
    enable = true;
    config = {
      style = "numbers,changes,header";
    };
  };

  # zoxide = cd replacement
  programs.zoxide = {
    enable = true;
    options = [
      "--cmd"
      "cd"
    ];
  };

  # fzf = fuzzy finder
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  # zellij = tmux but noob
  programs.zellij = {
    enable = true;
  };

  # vicinae
  programs.vicinae = {
    enable = true; # default: false
    systemd = {
      enable = true;
      autoStart = true; # default: false
    };
  };

  # === OTHERS ===

  # keepassxc
  xdg.autostart.enable = true;

  # Hermes agent
  services.hermes-agent = {
    enable = true;
    gateway.enable = true;
    environmentFiles = [ "/home/veryloooong/.config/hermes/env" ];
    environment = {
      # The Chrome-for-Testing build hermes downloads cannot load its shared
      # libraries on NixOS (exit 127). Point it at the system Chromium instead:
      # browser_tool_install skips the CfT download entirely once this is set,
      # so a `hermes tools` reinstall cannot break the browser again.
      AGENT_BROWSER_EXECUTABLE_PATH = "/run/current-system/sw/bin/chromium";
    };
    settings = {
      model = {
        default = "zai/glm-5.3-flash";
        provider = "auto";
      };
      # Local Chromium only; no cloud browser provider.
      browser.cloud_provider = "local";
      # Bots have no presence dot, so Hermes writes the bot's short
      # description instead: "Online" on connect, "Offline" on clean exit.
      gateway.platforms.telegram.extra = {
        status_indicator = true;
        status_online = "🟢 Online";
        status_offline = "🔴 Offline";
      };
    };
  };

  programs.hermes-agent = {
    enable = true;
    desktop.enable = true;
  };

  # do not touch
  home.stateVersion = "25.11";
}
