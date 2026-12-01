{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  cfg = config._custom.desktop.wayland-utils;
  inherit (config._custom.globals) isSandbox;

  wayfreeze = inputs.wayfreeze.packages.${pkgs.stdenv.hostPlatform.system}.wayfreeze;
  wodeo = inputs.wodeo.packages.${pkgs.stdenv.hostPlatform.system}.default;
  woge = inputs.woge.packages.${pkgs.stdenv.hostPlatform.system}.default;
  woice = inputs.woice.packages.${pkgs.stdenv.hostPlatform.system}.default;
  hyprpicker = inputs.hyprpicker.packages.${pkgs.stdenv.hostPlatform.system}.hyprpicker;
  play-notification-sound = pkgs.writeScriptBin "play-notification-sound" (
    builtins.readFile ./scripts/play-notification-sound.sh
  );
  color-picker = pkgs.writeScriptBin "color-picker" (builtins.readFile ./scripts/color-picker.sh);
  ruler = pkgs.writeScriptBin "ruler" (builtins.readFile ./scripts/ruler.sh);
  takeshot = pkgs.writeScriptBin "takeshot" (builtins.readFile ./scripts/takeshot.sh);
  recorder = pkgs.writeScriptBin "recorder" (builtins.readFile ./scripts/recorder.sh);
  tui-bluetooth = pkgs.writeScriptBin "tui-bluetooth" (builtins.readFile ./scripts/tui-bluetooth.sh);
  tui-bookmarks = pkgs.writeScriptBin "tui-bookmarks" (builtins.readFile ./scripts/tui-bookmarks.sh);
  tui-calendar = pkgs.writeScriptBin "tui-calendar" (builtins.readFile ./scripts/tui-calendar.sh);
  tui-email = pkgs.writeScriptBin "tui-email" (builtins.readFile ./scripts/tui-email.sh);
  tui-monitor = pkgs.writeScriptBin "tui-monitor" (builtins.readFile ./scripts/tui-monitor.sh);
  tui-music = pkgs.writeScriptBin "tui-music" (builtins.readFile ./scripts/tui-music.sh);
  tui-notes = pkgs.writeScriptBin "tui-notes" (builtins.readFile ./scripts/tui-notes.sh);
  tui-notes-obsidian = pkgs.writeScriptBin "tui-notes-obsidian" (
    builtins.readFile ./scripts/tui-notes-obsidian.sh
  );
  tui-rss = pkgs.writeScriptBin "tui-rss" (builtins.readFile ./scripts/tui-rss.sh);
  tui-wifi = pkgs.writeScriptBin "tui-wifi" (builtins.readFile ./scripts/tui-wifi.sh);
  theme-switch = pkgs.writeScriptBin "theme-switch" (builtins.readFile ./scripts/theme-switch.sh);
  color-scheme = pkgs.writeScriptBin "color-scheme" (builtins.readFile ./scripts/color-scheme.sh);
  # desktop layout (Esc, Tab, Ctrl, Super, arrows, F-keys) instead of the mobile one
  wvkbd = pkgs.wvkbd.overrideAttrs (oldAttrs: {
    makeFlags = (oldAttrs.makeFlags or [ ]) ++ [ "LAYOUT=deskintl" ];
    meta = oldAttrs.meta // {
      mainProgram = "wvkbd-deskintl";
    };
  });
in
{
  options._custom.desktop.wayland-utils.enable = lib.mkEnableOption { };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      _custom.hm = {
        home.packages = with pkgs; [
          pkgs._custom.shotclip
          libnotify # send notifications
          wl-clipboard
          theme-switch
          color-scheme
        ];

        home.shellAliases = {
          "cpt" = ''wl-copy --trim-newline "$@"'';
        };
      };
    })

    (lib.mkIf (cfg.enable && (!isSandbox)) {
      _custom.overlays = [
        (final: prev: {
          showmethekey = prev.showmethekey.overrideAttrs (oldAttrs: rec {
            version = "v1.15.1+g${inputs.showmethekey.shortRev or "dirty"}";
            src = inputs.showmethekey;
            patches = [ ./patches/showmethekey-remove-header.patch ];
          });
        })
      ];

      # allow gpu-screen-recorder to run as root
      security.wrappers.gsr-kms-server = {
        source = "${pkgs.gpu-screen-recorder}/bin/gsr-kms-server";
        capabilities = "cap_sys_admin+ep";
        owner = "root";
        group = "root";
        setuid = false;
      };

      _custom.hm = {
        home.packages = with pkgs; [
          mpvpaper # mpv as wallpaper
          grim # screenshoot utility
          hyprpicker # color picker
          showmethekey
          slurp # screenshoot utility
          swaybg
          woge # screenshot and image editor
          woice # trim audio
          wayfreeze # freeze display, only works on hyprland
          wodeo # trim videos
          wdisplays # control display outputs
          wf-recorder # screen recorder utility
          wl-mirror # mirror outputs
          wl-screenrec # screen recorder utility (faster)
          gpu-screen-recorder # screen recorder
          wlr-randr
          wlrctl # control keyboard, mouse and wm from cli
          wvkbd # on-screen keyboard, toggled from the quickshell control center
          cage # wm

          play-notification-sound
          color-picker
          ruler
          recorder
          takeshot

          tui-bluetooth
          tui-bookmarks
          tui-calendar
          tui-email
          tui-monitor
          tui-music
          tui-notes
          tui-notes-obsidian
          tui-rss
          tui-wifi
        ];

        xdg.configFile = {
          "woge/config.toml".source = ./dotfiles/woge-config.toml;
          "wodeo/config.toml".source = ./dotfiles/wodeo-config.toml;
        };
        xdg.dataFile."assets/notification.flac".source = ./assets/notification.flac;
      };
    })
  ];
}
