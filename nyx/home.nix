{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

{
  home.username = lib.mkForce "nyx";
  home.homeDirectory = lib.mkForce "/home/nyx";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    nodejs
    pkgs.devenv
    inputs.hytale-launcher.packages.${pkgs.system}.default
    inputs.nixvim-config.packages.${pkgs.system}.default
  ];

  imports = [
    inputs.umbriel.homeModules.default
    inputs.noctalia.homeModules.default
    inputs.reaper.homeModules.reaper
  ];

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "NyxInTime";
        email = "nyx@nyxintime.ca";
      };
      init.defaultBranch = "main";
      init.defaultObjectFormat = "sha256";
      pull.rebase = false;
      push.autoSetupRemote = true;
      push.followTags = true;
      merge.tool = "nvimdiff2";
    };
    signing = {
      format = "ssh";
      signByDefault = true;
      key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
    };
  };

  programs.bash = {
    enable = true;
    historyFileSize = 100000;
    historySize = 10000;
    shellAliases = {
      rebuild = "sudo nixos-rebuild switch --flake /home/nyx/.config/nixos/";
      update = "sudo nix flake update --flake /home/nyx/.config/nixos/";
      ssh-nyx = "ssh nyx@ssh.nyxintime.ca";
      ssh-testing = "ssh testing@ssh2.nicintime.ca";
      hypr = "start-hyprland";
      dawson-vpn = "sudo openfortivpn -c ~/.config/nixos/vpn-config.txt --saml-login";
      run-html = "xdg-open";
      html-server = "python3 -m http.server";
      nuclear-player = "playerctl --player=$(playerctl --list-all | grep org.webkit.app)";
      consume = "sudo nix-collect-garbage && nix-collect-garbage";
      nixvim-update = "sudo nix flake update nixvim-config";
    };
  };

  programs.starship = {
    enable = true;
    enableBashIntegration = true;
  };

  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.catppuccin-cursors.mochaMauve;
    name = "catppuccin-mocha-mauve-cursors";
    size = 24;
  };

  gtk = {
    enable = true;
    cursorTheme = {
      package = pkgs.catppuccin-cursors.mochaMauve;
      name = "catppuccin-mocha-mauve-cursors";
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {

      "Host *.nicintime.ca" = {
        ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
        AddressFamily = "inet";
      };
      "Host *.nyxintime.ca" = {
        ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
        AddressFamily = "inet";
      };
      "Host ssh-git.nicintime.ca" = {
        ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
        AddressFamily = "inet";
      };

    };
  };

  programs.umbriel = {
    enable = true;
  };

  home.file.".config/umbriel/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink /home/nyx/.config/dotfiles/umbriel/config.toml;

  programs.noctalia = {
    enable = true;

    settings = {
      # This may also be a string or path to a .toml file.
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };

      wallpaper = {
        enabled = true;
        default.path = "/home/nix/.config/wallpaper/wallpaper3/jpg";
      };
    };
  };

  programs.reaper.activation.allowRunning = true;

  programs.reaper = {
    enable = true;
    extensions = {
      reapack.enable = true;
      sws = {
        enable = true;
        colors = [
          "#F5E0E6"
          "#F2CDCD"
          "#F5C2E7"
          "#CBA6F7"
        ];
      };
    };

    preferences = {
      general.startupSettings.showSplashScreenOnStartup = false;
      project.trackSendDefaults.trackVolumeFaderGain = -10.0;
      plugIns.reascript.python.enable = true;
    };
  };

  #xdg.userDirs = {
  #enable = true;
  #createDirectories = true;
  #};

}
