# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./modules/zscroll.nix
    ];

   services.greetd = {
    enable = true;
    settings = {
      default_session = {
        user = "greeter";
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-user-session --asterisks --theme \"border=cyan;container=black;text=white\" --cmd \"uwsm start hyprland-uwsm.desktop\" --sessions ${config.services.displayManager.sessionData.desktops}/share/xsessions:${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
      };
    };
  }; 

systemd.services.greetd.serviceConfig = {
  Type = "idle";
  StandardInput = "tty";
  StandardOutput = "tty";
  StandardError = "journal";
  TTYReset = true;
  TTYHangup = true;
  TTYVTDisallocate = true;
  };

  #tailscale
  services.tailscale.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # Bootloader.
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "nodev";
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.useOSProber = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";

  networking.hostName = "nixos"; # Define your hostname.
  #networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  boot.kernelModules = ["rtw89_8852ce"];

  # ssh agent 
  programs.ssh.startAgent = true;

  #ollama
  systemd.services.ollama.serviceConfig.SupplementaryGroups = [ "render" "video" ];
  services.ollama = {
    enable = true;

    package = pkgs.ollama-vulkan;

    loadModels = [ "qwen2.5-coder:14b" "qwen2.5-coder:1.5b-base" "qwen3:14b" ];

    environmentVariables = {
      OLLAMA_VULKAN = "1";
      OLLAMA_IGPU_ENABLE = "1";
      OLLAMA_CONTEXT_LENGTH = "8192";
    };
  };

  # docker
  virtualisation.docker.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # dark mode
  programs.dconf.enable = true;
  environment.sessionVariables = {
    GTK_THEME = "Adwaita:dark";
    XDG_DATA_DIRS = [
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
    ];
  };

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = false;
  services.desktopManager.plasma6.enable = true;
  services.displayManager.defaultSession = "hyprland";
  services.displayManager.autoLogin = {
    enable = true;
    user = "henrik";
  };
  #generate apropos db
  documentation.man.cache.enable = true;

  # Shell
  programs.zsh = {
  enable = true;
  autosuggestions.enable = true;
  syntaxHighlighting.enable = true;
  ohMyZsh = {
    enable = true;
    theme = "robbyrussell";
    plugins = [ 
      	"git" 
      	"common-aliases" 
      ];
    };
  };
  # Hyprland
  programs.hyprland = {
    enable = true;
    xwayland.enable = true; #x11 support
    withUWSM = true;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

 services.keyd = {
  enable = true;
  # Ctrl+Alt -> AltGr mappings for the German layout, disabled since switching to us intl
  # keyboards.default = {
  #   ids = [ "*" ];
  #   settings = {
  #     "control+alt" = {
  #       "7" = "G-7";
  #       "8" = "G-8";
  #       "9" = "G-9";
  #       "0" = "G-0";
  #       "q" = "G-q";
  #       "minus" = "G-minus";
  #       "rightbrace" = "G-rightbrace";
  #     };
  #   };
  # };
};

  services.keyd.keyboards.corsair-mouse = {
  ids = [ "1b7e:1b1c" ];
  settings = {
    main = {
      "4" = "back";
      "3" = "forward";
    };
  };
};
  
  hardware.graphics = {
  	enable = true;
  	enable32Bit = true;
  };

  programs.steam = {
  	enable = true;
  	remotePlay.openFirewall = true;
  	dedicatedServer.openFirewall = true;
  };

  # Configure console keymap
  console.useXkbConfig = true; # use xkb layout (us intl) in the tty too

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."henrik" = {
    isNormalUser = true;
    description = "Henrik Wöbel";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    shell = pkgs.zsh;
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  programs.chromium = {
    enable = true;
    defaultSearchProviderEnabled = true;
    defaultSearchProviderSearchURL = "https://duckduckgo.com/?q={searchTerms}";
    defaultSearchProviderSuggestURL = "https://duckduckgo.com/ac/?q={searchTerms}&type=list";
  };

  programs.localsend = {
    enable = true;
    openFirewall = true;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
	vim
	wget
	fastfetch
	kitty
	firefox
	git
	unzip
	curl
	docker
	lazydocker
	thunderbird
	libreoffice
	python3
	nodejs
	keyd
	waybar
	dunst
	rofi
	awww
	imagemagick
	hyprlock
	hypridle
	wlogout
	networkmanagerapplet
	hyprlauncher
	font-awesome
	btop
	inotify-tools
	psmisc
	nerd-fonts.jetbrains-mono
	playerctl
	python3Packages.setuptools
	ghostty
	hyprshot
	stow
	bluetui
	htop
	neovim
	oh-my-zsh
	zsh-syntax-highlighting
  	zsh-autosuggestions
	yazi
	evtest
	eza
	zoxide
	fzf
	swappy
	gnome-themes-extra
	dconf
	gsettings-desktop-schemas
	glib
	wl-clipboard
	cliphist
	wtype
	wofi-emoji
	spotify
	devenv
	direnv
	librespeed-cli
	ungoogled-chromium
	kdePackages.dolphin
	tree-sitter
	gnumake
	tuigreet
	cmatrix
	lavat
	openvpn
	cowsay
	lolcat
	geogebra
	remnote
	steam
	gcc
	(writeShellScriptBin "vpn" ''
	cd ~/thowl
	sudo openvpn --config ~/thowl/stud.th-owl.de_3.ovpn
	'')
	#dolphin
	kdePackages.dolphin
    	kdePackages.dolphin-plugins  
    	kdePackages.kdegraphics-thumbnailers
    	kdePackages.kio-extras        
    	kdePackages.ffmpegthumbs      
    	kdePackages.ark               
    	kdePackages.systemsettings    
    	kdePackages.breeze            
    	kdePackages.qqc2-desktop-style
    	libsForQt5.qt5ct              
    	kdePackages.qt6ct             
	kdePackages.knewstuff
	kdePackages.kirigami
	discord
	bruno
	sqlite
	keepassxc
	mosquitto
	ollama-rocm
	vulkan-tools
	opencode
  cbonsai
  openssl
  gh
  raylib
  jetbrains.idea # IntelliJ IDEA (unified, formerly idea-ultimate)
  bluej
  brightnessctl
  ];

  fonts.packages = with pkgs; [
	font-awesome
	nerd-fonts.symbols-only
	nerd-fonts.jetbrains-mono
  ];

  nix.gc = {
	automatic = true;
	dates = "weekly";
	options = "--delete-older-than 30d";
  };

  # Git
  programs.git = {
  enable = true;
  config = {
    user = {
      name = "Henrik Wöbel";
      email = "henrik.woebel@gmail.com";
    };
    
    init.defaultBranch = "dev";
    
    pull.rebase = true;
    
    core.editor = "nvim";
    
    color.ui = true;
    
    push.autoSetupRemote = true;
    
    alias = {
      st = "status";
      co = "checkout";
      br = "branch";
      cm = "commit -m";
      lg = "log --oneline --graph --decorate";
    };
  };
};

  xdg = {
    mime.enable = true;
    menus.enable = true;
    portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-hyprland pkgs.kdePackages.xdg-desktop-portal-kde ];
    };
  };

  environment.etc."xdg/menus/applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

  security.polkit.enable = true;
  systemd.user.services.polkit-kde-authentication-agent-1 = {
    description = "polkit-kde-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
