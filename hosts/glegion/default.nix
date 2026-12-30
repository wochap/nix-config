{
  config,
  lib,
  pkgs,
  ...
}:

let
  userName = "gean";
  hmConfig = config.home-manager.users.${userName};
  configDirectory = "${hmConfig.home.homeDirectory}/nix-config";
in
{
  imports = [
    ./hardware-configuration.nix
    ./hardware.nix
  ];

  config = {
    _custom.globals.userName = userName;
    _custom.globals.homeDirectory = "/home/${userName}";
    _custom.globals.configDirectory = configDirectory;
    _custom.globals.preferDark = true;

    _custom.archetypes.wm-wayland-desktop.enable = true;

    _custom.security.sops.enablePersonalSecrets = true;

    _custom.programs.weeb.enable = true;

    # cli
    _custom.programs.core-utils-extra-linux.enable = true;
    _custom.programs.core-utils-linux.enable = true;
    _custom.programs.geancam.enable = true;
    _custom.programs.geancam.settings.render.profile = "glegion";
    _custom.programs.nix-direnv.enable = true;

    # gui
    _custom.programs.dolphin.enable = true;
    _custom.programs.electron.enable = true;
    _custom.programs.gtk.enable = true;
    _custom.programs.imv.enable = true;
    _custom.programs.mongodb.enable = true;
    _custom.programs.obs-studio.enable = true;
    _custom.programs.thunar.enable = true;
    _custom.programs.thunar.daemonEnable = true;
    _custom.programs.qt.enable = true;
    _custom.programs.zathura.enable = true;
    _custom.programs.fi.enable = true;
    _custom.programs.fi.openFirewall = true;
    _custom.programs.fi.opensnitchRule = true;

    _custom.programs.others-linux.enable = true;

    # tui
    _custom.programs.figlet.enable = true;
    _custom.programs.fontpreview-kik.enable = true;

    # cli
    _custom.programs.bat.enable = true;
    _custom.programs.core-utils-extra.enable = true;
    _custom.programs.core-utils.enable = true;
    _custom.programs.dircolors.enable = true;
    _custom.programs.fzf.enable = true;
    _custom.programs.git.enable = true;
    _custom.programs.git.settings = {
      user = {
        email = config._custom.globals.secrets.personal.email;
        name = "wochap";
        signingKey = config._custom.globals.secrets.personal.email;
      };
      commit.gpgSign = true;
      core.sshCommand = "ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes";
    };
    _custom.programs.lazygit.enable = true;
    _custom.programs.lsd.enable = true;
    _custom.programs.ptsh.enable = true;
    # _custom.programs.rod.enable = true;
    _custom.programs.texlive.enable = true;
    _custom.programs.zk.enable = true;
    _custom.programs.zoxide.enable = true;
    _custom.programs.zsh.enable = true;
    # tmux and kitty still use zsh
    _custom.programs.zsh.isDefault = false;

    # dev
    _custom.programs.lang-c.enable = true;
    _custom.programs.lang-go.enable = true;
    _custom.programs.lang-lua.enable = true;
    _custom.programs.lang-nix.enable = true;
    _custom.programs.lang-python.enable = true;
    _custom.programs.lang-qt.enable = true;
    _custom.programs.lang-ruby.enable = true;
    _custom.programs.lang-rust.enable = true;
    _custom.programs.lang-web.enable = true;
    _custom.programs.tools.enable = true;

    # gui
    _custom.programs.discord.enable = true;
    _custom.programs.firefox.enable = true;
    _custom.programs.foot.enable = true;
    _custom.programs.foot.enableSystemd = true;
    _custom.programs.foot.settings.main = {
      initial-window-size-pixels = "1440x900";
      workers = 8;
    };
    _custom.programs.kitty.enable = true;
    _custom.programs.kitty.enableSystemd = true;
    _custom.programs.mpv.enable = true;
    _custom.programs.qutebrowser.enable = true;
    _custom.programs.vscode.enable = true;

    # tui
    _custom.programs.amfora.enable = true;
    _custom.programs.btop.enable = true;
    _custom.programs.btop.enableCuda = true;
    _custom.programs.less.enable = true;
    _custom.programs.lynx.enable = true;
    _custom.programs.neovim.enable = true;
    _custom.programs.newsboat.enable = true;
    _custom.programs.presenterm.enable = true;
    _custom.programs.tmux.enable = true;
    _custom.programs.tmux.enableSystemd = true;
    _custom.programs.urlscan.enable = true;
    _custom.programs.yazi.enable = true;
    _custom.programs.youtube.enable = true;
    _custom.programs.zellij.enable = true;
    _custom.programs.ai-agents.enable = true;
    _custom.programs.ai-agents.enableSkills = true;
    _custom.programs.ai-agents.enableInstructions = true;
    _custom.programs.ai-agents.cartridge.enable = true;
    _custom.programs.ai-agents.llmBench.enable = true;
    _custom.programs.ai-agents.sessionTap = {
      enable = true;
      sourceId = "glegion";
      sourceName = "glegion";
      enableHub = true;
      tokenSecret.sopsFile = ../../secrets-sops/local.yaml;
      tokenSecret.sopsKey = "local-sessiontap-hub-token-glegion";
      hubSources.sandbox = {
        sopsFile = ../../secrets-sops/local.yaml;
        sopsKey = "local-sessiontap-hub-token-sandbox";
      };
      remote.interfaces = [ "wlan0" ];
    };

    # phone (MuxPod)
    _custom.user.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPzVqcd/VqzEG+cmb8lOcmJqAQ2JTJ0WKbLPx/MPH5pJ gpoco"
    ];

    _custom.services.tailscale = {
      enable = true;
      loginServer = "https://hs.geanmar.com";
      enableOperator = true;
      startOnBoot = false;
      # keep ssh reachable on the LAN
      sshOnlyTailnet = false;
    };
    _custom.services.remote-desktop.host = {
      enable = true;
      interfaces = [
        "wlan0"
        "tailscale0"
      ];
      credentials.sopsFile = ../../secrets-sops/local.yaml;
    };
    _custom.services.android.enable = true;
    # _custom.services.android.enableSdk = true;
    _custom.services.podman.enable = true;
    _custom.services.podman.rootless = true;
    _custom.services.podman.dockerCompat = true;
    _custom.services.docker.enable = false;

    _custom.services.media = {
      enable = false;
      dataRoot = "/mnt/storage/media-server";
      # AMD iGPU (PCI 06:00.0) is /dev/dri/renderD128; the dGPU stays off.
      services.jellyfin.enable = true;
      services.jellyfin.hardwareAcceleration = "vaapi";
      services.seerr.enable = true;
      services.sonarr.enable = true;
      services.radarr.enable = true;
      services.prowlarr.enable = true;
      services.flaresolverr.enable = true;
      services.qbittorrent.enable = true;
      services.bazarr.enable = true;
      services.lazylibrarian.enable = true;
      services.calibreWeb.enable = true;
      services.audiobookshelf.enable = true;
      declarative = {
        enable = true;
        admin.username = "wochap";
        admin.passwordSecret = {
          sopsFile = ../../secrets-sops/local.yaml;
          sopsKey = "local-media-admin-password";
        };
        apiKeys =
          lib.genAttrs [ "sonarr" "radarr" "prowlarr" "seerr" ] (name: {
            sopsFile = ../../secrets-sops/local.yaml;
            sopsKey = "local-media-${name}-api-key";
          })
          // {
            # Generated by this host's LazyLibrarian, so the key is per host.
            lazylibrarian = {
              sopsFile = ../../secrets-sops/local.yaml;
              sopsKey = "local-media-gdesktop-lazylibrarian-api-key";
            };
          };
      };
    };
    # Media UIs other household members use, reachable from the LAN as
    # https://<name>.glegion.geanmar.com. They rely on the app's own login: their
    # mobile/TV apps cannot complete the web-gate Basic Auth cookie dance.
    # Admin UIs (sonarr, radarr, ...) stay loopback-only.
    # _custom.services.web-gate.proxies.jellyfin.expose.enable = true;
    # _custom.services.web-gate.proxies.seerr.expose.enable = true;
    # _custom.services.web-gate.proxies.audiobookshelf.expose.enable = true;
    # _custom.services.web-gate.proxies.calibre-web.expose.enable = true;
    # Also over the tailnet; needs the glegion records and "glegion:443" in
    # the headscale policy, both commented out in hosts/gvps/default.nix.
    # _custom.services.web-gate.tailnet.enable = true;

    # LAN exposure follows the laptop: DDNS points *.glegion.geanmar.com at
    # its current IP, and port 443 opens only on the trusted connections.
    _custom.services.web-gate.domain = "glegion.geanmar.com";
    _custom.services.web-gate.acme.credentialSecret.sopsFile = ../../secrets-sops/server.yaml;
    _custom.services.web-gate.acme.credentialSecret.sopsKey = "server-cloudflare-dns-api-token";
    _custom.services.web-gate.ddns.enable = true;
    _custom.services.web-gate.ddns.zone = "geanmar.com";

    # Binary caches in both directions; builds go to gdesktop when reachable.
    # Secrets and *.pub files: see modules/nixos/services/nix-cache/README.md.
    _custom.services.nix-cache = {
      server.enable = true;
      server.signingKey.sopsFile = ../../secrets-sops/local.yaml;
      server.signingKey.sopsKey = "local-nix-cache-glegion-signing-key";
      server.htpasswd.sopsFile = ../../secrets-sops/local.yaml;
      server.htpasswd.sopsKey = "local-nix-cache-htpasswd";
      client.caches.gdesktop = {
        url = "https://cache.gdesktop.geanmar.com";
        publicKey = lib.fileContents ../gdesktop/nix-cache.pub;
      };
      client.netrc.sopsFile = ../../secrets-sops/local.yaml;
      client.netrc.sopsKey = "local-nix-cache-netrc";
      # Same builder twice: LAN (DDNS) and tailnet (MagicDNS). The
      # unreachable one is skipped after 3 s; the lower speedFactor makes
      # Nix prefer the LAN route when both answer. Nix offers every job to a
      # builder first and builds locally only once its slots are full, so a
      # small maxJobs leaves the overflow to glegion. Each job still gets all
      # of gdesktop's cores (cores = 0).
      remoteBuilds.machines."gdesktop.geanmar.com" = {
        hostKey = lib.fileContents ../gdesktop/ssh-host.pub;
        maxJobs = 8;
      };
      remoteBuilds.machines."gdesktop.tail.geanmar.com" = {
        hostKey = lib.fileContents ../gdesktop/ssh-host.pub;
        maxJobs = 8;
        speedFactor = 1;
      };
      # gvps builds and substitutes here over the tailnet.
      remoteBuilds.serve.enable = true;
      remoteBuilds.serve.authorizedKeys = [ (lib.fileContents ../gvps/ssh-host.pub) ];
    };

    # NetworkManager connection names where LAN vhosts open and DDNS updates.
    _custom.services.web-gate.trustedConnections =
      config._custom.globals.secrets.networks.trustedConnections;

    _custom.services.ai.enable = true;
    _custom.services.ai.enableCuda = true;
    _custom.services.ai.enableHandy = true;
    _custom.services.ai.enableOllama = true;
    _custom.services.ai.enableOllamaFlashAttention = true;
    _custom.services.ai.ocr.enable = true;
    _custom.services.ai.pdfIngest.enable = true;
    # _custom.services.ai.enableNextjsOllamaLlmUi = false;
    _custom.services.ai.enableOpenWebui = true;
    _custom.services.ai.enableSupertonic = true;
    _custom.services.ai.asr.enable = true;
    # 8 GB VRAM: the 1.7B model in bf16 leaves room for two 240 s chunks.
    _custom.services.ai.asr.batchSize = 2;
    _custom.services.ai.enableOmniRoute = true;
    _custom.services.ai.enableFirecrawl = true;
    _custom.services.ai.webscoop.enable = true;
    _custom.services.ai.wosarcher.enable = true;
    _custom.services.ai.wosarcher.jev.enable = true;
    _custom.services.ai.wosarcher.profile = "jev";
    _custom.services.ai.wosarcher.passwordHashSecret.sopsFile = ../../secrets-sops/local.yaml;
    _custom.services.ai.wosarcher.passwordHashSecret.sopsKey = "local-wosarcher-password-hash";
    # gdesktop's exposed services resolve through the public
    # *.gdesktop.geanmar.com record, e.g. https://wosarcher.gdesktop.geanmar.com.
    # _custom.services.ai.openDesign.enable = true;
    # _custom.services.ai.comfyui.enable = true;
    _custom.services.ai.comfyui.extraPipPackages = [ "gguf>=0.13.0" ];
    # 8 GB VRAM (RTX 4060): the embedding model takes ~7.1 GB at 24k context
    # (2.4 GB weights, 3.4 GB KV cache, 1.3 GB compute), and even the Q4_K_M
    # reranker needs ~5.4 GB, so both cannot stay resident. The reranker stays
    # off; retrieval uses embedding order. The settings below are kept for
    # reference.
    # _custom.services.ai.reranker.enable = true;
    _custom.services.ai.reranker.model = "Qwen/Qwen3-Reranker-4B";
    _custom.services.ai.reranker.modelUrl =
      "https://huggingface.co/giladgd/Qwen3-Reranker-4B-GGUF/resolve/main/Qwen3-Reranker-4B.Q4_K_M.gguf";
    _custom.services.ai.reranker.modelSha256 =
      "941f7d1d1524251c026a797b803ac9575545c5d7aa19b26e0e49661d7720af49";
    _custom.services.ai.ollamaEmbeddingModel = "glegion-qwen3-embedding:4b";
    _custom.services.ai.enableArticle = true;
    _custom.services.ai.agenttapServer.enable = true;
    _custom.services.ai.agenttapServer.models = [
      "claude/claude-fable-5-2"
      "claude/claude-opus-5-6"
      "claude/claude-sonnet-5-6"
      "claude/claude-haiku-5-5"
      "agy/gemini-4-argon"
      "agy/gemini-4-neon"
      "agy/gemini-4-hydrogen"
    ];
    # _custom.services.ai.briefing.enable = true;

    _custom.services.rsshub.enable = true;
    _custom.services.searxng.enable = true;
    _custom.services.webhook.enable = true;
    _custom.services.wobook.enable = true;
    _custom.services.wobook.chromiumExtensionIds = [ "ebfpmpkefhflcollelnidjebejlgbmji" ];
    _custom.services.interception-tools.enable = true;
    _custom.services.ipwebcam.enable = true;
    _custom.services.kdeconnect.enable = true;
    _custom.services.tt.enable = true;

    _custom.services.syncthing.enable = true;
    _custom.services.syncthing.enableDotfiles = true;
    _custom.services.virt.enable = false;

    _custom.gaming.emulators.enable = false;
    _custom.gaming.steam.enable = true;
    _custom.gaming.utils.enable = true;
    # _custom.gaming.tweaks.enable = true;

    # init_on_free costs real throughput on this laptop; keep the rest of the hardening
    _custom.security.kernel.zeroOnFree = false;
    _custom.security.gpg.enableLuksIntegration = true;
    _custom.security.gpg.enableGpgAgent = true;
    _custom.security.gnome-keyring.enable = true;
    _custom.security.gnome-keyring.enableSshAgent = true;

    # `ssh gvps`; hs.geanmar.com is the Cloudflare DNS-only A record for gvps
    programs.ssh.extraConfig = ''
      Host gvps
        HostName hs.geanmar.com
        User gean
    '';
    _custom.security.gnome-keyring.enableLuksIntegration = true;
    _custom.security.kwallet.enable = false;

    _custom.system.apple.enable = false;
    _custom.system.windows.enable = true;
    _custom.system.windows.enableSamba = false;
    _custom.system.user.password = "$y$j9T$GChzlCM7cdSrWM/gynZTB/$S6k/k6zVDWfl0HBBdJ0lRT1XfGKSQ8lIbtplYgQLgp2";

    _custom.desktop.gtk.bookmarks = [ "file:///mnt/storage Storage" ];

    _custom.desktop.greetd.enable = true;
    _custom.desktop.greetd.enableAutoLogin = true;
    _custom.desktop.greetd.enableLuksIntegration = true;

    _custom.desktop.hyprland.enable = true;
    _custom.desktop.hyprland.isDefault = true;

    _custom.desktop.quickshell.lock.fingerprint.enable = true;
    _custom.desktop.quickshell.authDialogs.enable = true;
    _custom.desktop.quickshell.authDialogs.polkit = true;
    _custom.desktop.quickshell.authDialogs.pinentry = true;
    _custom.desktop.quickshell.authDialogs.askpass = true;
    _custom.desktop.quickshell.authDialogs.prompter = true;
    _custom.desktop.quickshell.authDialogs.phraseSecret.sopsFile = ../../secrets-sops/local.yaml;
    _custom.desktop.quickshell.authDialogs.phraseSecret.sopsKey = "local-auth-phrase";

    _custom.desktop.hyprland.uwsmSessionVariables = {
      IGPU_CARD = "$(readlink -f /dev/dri/by-path/pci-0000:06:00.0-card)";
      DGPU_CARD = "$(readlink -f /dev/dri/by-path/pci-0000:01:00.0-card)";
      # Use iGPU for hyprland
      AQ_DRM_DEVICES = "$(readlink -f /dev/dri/by-path/pci-0000:06:00.0-card)";

      # Tells every app to use my iGPU unless I specially instruct it not to
      # I would have to use the `nvidia-offload` command
      # This also speeds up the startup time of apps using GPU, because my nvidia card is always powered off
      # source: https://sw.kovidgoyal.net/kitty/faq/#why-does-kitty-sometimes-start-slowly-on-my-linux-system
      # source: https://github.com/Einjerjar/nix/blob/172d17410cd0849f7028f80c0e2084b4eab27cc7/home/vars.nix#L30
      # source: https://github.com/NixOS/nixpkgs/pull/139354#issuecomment-926942682
      __EGL_VENDOR_LIBRARY_FILENAMES = "${config.hardware.graphics.package}/share/glvnd/egl_vendor.d/50_mesa.json:${config.hardware.nvidia.package}/share/glvnd/egl_vendor.d/10_nvidia.json";
      __GLX_VENDOR_LIBRARY_NAME = "mesa";

      # env variables for starting hyprland with discrete gpu
      # NOTE: This is specific to glegion host with nvidia
      # to enable using the HDMI port connected directly to the dGPU
      # export __EGL_VENDOR_LIBRARY_FILENAMES=
      # export AQ_DRM_DEVICES=$IGPU_CARD:$DGPU_CARD
    };

    _custom.desktop.mail.enable = true;
    _custom.desktop.mail.accounts.personal = {
      primary = true;
      flavor = "gmail.com";
      address = config._custom.globals.secrets.personal.email;
      name = "Personal";
      passwordSecret.sopsFile = ../../secrets-sops/personal.yaml;
      passwordSecret.sopsKey = "personal-mail-password";
      sync = "lieer";
      inboxKey = "P";
      color = "red";
      pgpKey = "E73095E1";
      signatureLines = [
        [
          "Gean Marroquin"
          "Software Engineer"
        ]
        [ "https://geanmar.com" ]
        [ "GPG: E73095E1" ]
      ];
      # hooks.arrive = [
      #   {
      #     from = "*@gmail.com";
      #     command = "";
      #   }
      # ];
    };

    _custom.desktop.calendar.accounts.personal = {
      name = "personal";
      primary = true;
      primaryCollection = config._custom.globals.secrets.personal.email;
    };

    _custom.desktop.contacts.enable = true;
    _custom.desktop.contacts.accounts.personal = {
      name = "personal";
    };

    _custom.desktop.home-screen.enable = true;
    _custom.desktop.home-screen.finnhub.enable = true;
    _custom.desktop.home-screen.fred.enable = true;
    _custom.desktop.home-screen.etherscan.enable = true;
    _custom.desktop.audio.enableEasyeffects = true;
    _custom.desktop.audio.enableNoisetorch = true;
    _custom.desktop.mouseless.enable = true;
    _custom.desktop.networking.enableWifi = true;
    _custom.desktop.networking.enableLocalSend = true;
    _custom.desktop.networking.enableOpenSnitch = true;
    _custom.desktop.plymouth.enable = false;
    _custom.desktop.power-management.enableLegion = true;
    _custom.desktop.power-management.enableBatty = true;
    _custom.desktop.power-management.cpupowerGui.enable = true;
    _custom.desktop.power-management.cpupowerGui.args = [
      "--performance"
      "profile"
      "Performance"
    ];
    _custom.desktop.power-management.powertop.enable = true;
    _custom.desktop.power-management.powertop.keyboard = {
      enable = true;
      idVendor = "048d";
      idProduct = "c104";
    };
    _custom.desktop.udev-rules.enable = true;
    _custom.desktop.udev-rules.canDisableGlegionKbd = false;
    _custom.desktop.hyprsunset.enable = true;
    # TODO: test config for woluma, tune thresholds with `woluma watch --raw`
    _custom.desktop.woluma.enable = true;
    _custom.desktop.woluma.enableSystemd = true;
    _custom.desktop.woluma.settings = {
      general = {
        settle = "2s";
        transition = "400ms";
        manual_override = "until-rule-change";
      };
      hysteresis.luma = 5;
      outputs.eDP-1 = {
        backlight = "amdgpu_bl1";
        rules = [
          {
            name = "bright";
            when.luma = ">= 70";
            brightness = 40;
            run = [ "notify-send \"woluma\" \"$WOLUMA_RULE on $WOLUMA_OUTPUT\"" ];
          }
          {
            name = "default";
            brightness = 70;
            run = [ "notify-send \"woluma\" \"$WOLUMA_RULE on $WOLUMA_OUTPUT\"" ];
          }
        ];
      };
    };
    # fix blurry cursor on GTK 3 apps
    # update catppuccin cursor NOMINAL_SIZE
    # TODO: remove after updating gtk to 4.18
    # source: https://blogs.kde.org/2024/10/09/cursor-size-problems-in-wayland-explained/#my-fix-or-shall-we-say-workaround
    # source: https://gitlab.gnome.org/GNOME/gtk/-/merge_requests/7722
    # source: https://bbs.archlinux.org/viewtopic.php?id=299624
    _custom.desktop.cursor.name = "catppuccin-mocha-dark-cursors";
    _custom.desktop.cursor.size = 24;

    _custom.sandbox.enable = true;
    _custom.sandbox.internetInterface = "wlan0";

    # Setup keyboard
    services.xserver.xkb = {
      layout = "us";
      model = "pc104";
      variant = "";
      options = "compose:ralt";
    };

    # Enable touchpad support (enabled default in most desktopManager).
    services.libinput = {
      enable = true;
      touchpad.naturalScrolling = true;
      touchpad.tapping = true;
    };

    time.timeZone = "America/Panama";

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "23.11"; # Did you read the comment?

    # This value determines the Home Manager release that your
    # configuration is compatible with. This helps avoid breakage
    # when a new Home Manager release introduces backwards
    # incompatible changes.
    #
    # You can update Home Manager without changing this value. See
    # the Home Manager release notes for a list of state version
    home-manager.users.${userName}.home.stateVersion = "23.11";
  };
}
