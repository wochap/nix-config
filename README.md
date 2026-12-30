# Personal NixOS configuration

[NixOS](https://nixos.org/) and [home-manager](https://github.com/nix-community/home-manager) config files are merged.

<details>
  <summary>DWL</summary>

[DWL](https://github.com/wochap/nix-config/tree/dwl-ags)

![](https://i.imgur.com/TmgUC5J.jpg)
![](https://i.imgur.com/jBtseU6.jpg)

</details>

## Installaion

<details>
  <summary>Install from scratch</summary>

### Install NixOS

1. Follow the [manual](https://nixos.org/manual/nixos/stable/) and install NixOS with any desktop environment and reboot.

1. Update the generated nixos configuration in `/etc/nixos/configuration.nix`.

   The new configuration must have: user configuration, `flakes` enabled, `cachix` (optional), `git`, `git-crypt`, internet setup, `firewall` disabled

   Check the [configuration.nix](configuration-example.nix) example

### Install host config

Reboot into NixOS, login with the user you created

1. Connect to internet

   ```
   # The following commands will work if you enabled `networking.networkmanager.enable = true;`
   $ nmtui
   $ ping google.com
   ```

   If `ping google.com` doesn't work, try updating your DNS

   ```
   $ vim /etc/resolv.conf
   # add `nameserver 8.8.8.8` to `/etc/resolv.conf`
   ```

1. Use local cachix, if you have 2 machines using the same nix config/channels (optional)

   ```
   # Run on another machine, with nixos installed
   $ nix-serve -p 8080

   # On current/new machine, test
   $ curl http://192.168.x.x:8080/nix-cache-info
   ```

   On the current/new machine, update `nix.settings.substituters` config, add `http://192.168.x.x:8080`, then restart

1. Clone this repository into `/home/<username>/.config/nix-config`

   ```
   $ git clone https://github.com/wochap/nix-config.git ~/.config/nix-config
   ```

1. Add the following to `/root/.gitconfig`

   ```
   [safe]
     directory = /home/gean/nix-config
     directory = /home/gean/.cache/nix/tarball-cache-v2
   ```

   ```
   $ sudo chown -R gean:gean ~/.cache/nix
   ```

1. Rebuild nixos with the host's specific config, for example, heres's a rebuild for my `gdesktop`

   **WARNING:** First `nixos-rebuild` with device config can take several hours, maybe you want to disable some modules

   ```
   # Go to nix-config folder
   $ cd /home/<username>/.config/nix-config
   $ nixos-rebuild boot --flake .#gdesktop
   # or if you want to switch to a specialisation
   # $ nixos-rebuild switch --flake .#gdesktop --specialisation hyprland-specialisation
   # or if you want to generate a new profile
   # $ nixos-rebuild switch --flake .#gdesktop --profile-name hyprland-specialisation
   # or with nh
   # $ nh os switch .#nixosConfigurations.gdesktop

   $ nh os switch . -H glegion
   # $ nh os switch . -H glegion --target-host gean@192.168.x.x
   ```

   Reboot so changes take effect

   **NOTE:** If you encounter an error related to `home-manager`, it is likely due to a file collision, and you will need to remove a file. You can identify which files are in conflict with the following command: `systemctl status home-manager-<username>.service`. After resolving all the collisions, you can restart the `home-manager-<username>.service`.

1. Set password for new user `<username>` if you haven't
   ```
   # for example
   $ passwd gean
   ```

</details>

<details>
  <summary>Install from another NixOS machine</summary>

Check [pxe/README.md](/pxe/README.md)

</details>

## Post install

1. Install ssh keys

   Copy `.ssh` backup folder to `/home/<username>/.ssh`

   ```
   $ chmod 600 ~/.ssh/*
   $ ssh-add <PATH_TO_PRIVATE_KEY>
   ```

1. Install sops age key

   - Restore `~/.config/sops/age/keys.txt`
   - Rebuild nixos

1. Unlock secrets folder

   Copy `git-crypt-key` backup

   ```
   $ cd /home/<username>/.config/nix-config
   $ git-crypt unlock /path/to/git-crypt-key
   ```

1. Install gpg keys

   ```
   $ gpg --import private.key
   ```

1. Install npm packages

   ```sh
   # tools
   npm i -g --ignore-scripts webtorrent-cli

   # agents
   npm i -g --ignore-scripts @anthropic-ai/claude-code @openai/codex @qwen-code/qwen-code
   # bun add -g --ignore-scripts @oh-my-pi/pi-coding-agent
   bun add -g --ignore-scripts @earendil-works/pi-coding-agent

   # agents tools
   npm i -g --ignore-scripts @fission-ai/openspec

   # required by personal nvim config
   npm i -g --ignore-scripts ts-node @styled/typescript-styled-plugin
   ```

1. Setup Syncthing (http://localhost:8384)
1. Setup desktop wallpaper (optional)
   ```
   $ awww img ~/Pictures/backgrounds/<IMAGE_NAME>
   ```
1. Setup [Neovim](https://github.com/wochap/nvim) configuration
1. Setup qt look and feel

   Read instructions to change theme in `modules/nixos/desktop/wm-addons/qt/README.md`

   Open `qt5ct and qt6ct` and update style and fonts
   - style: Darkly
   - change font size to 10

1. Setup betterdiscord (optional)
   ```
   $ betterdiscordctl install
   ```
   Enable theme from discord > betterdiscordctl settings
1. Enable WebRTC PipeWire support in chrome (wayland only)

   Go to chrome://flags/ and enable `WebRTC PipeWire support`

1. Sync `vscode`, `firefox`, `chrome`, `omniroute` (optional)

   > NOTE: Default theme for firefox and chrome have better dark/light theme support

1. Setup mail (optional)

   Read instruction in `modules/nixos/desktop/wm-addons/mail/README.md`

1. Setup calendar (optional)

   Read instruction in `modules/nixos/desktop/wm-addons/calendar/README.md`

1. Setup contacts (optional)

   Read instruction in `modules/nixos/desktop/wm-addons/contacts/README.md`

1. [Waydroid](https://nixos.wiki/wiki/WayDroid) (optional)
1. [Flatpak](https://nixos.wiki/wiki/Flatpak) (optional)

1. Setup steam (optional)

   Run steam, login, setup proton.

## Usage

- Switch between themes

  ```sh
  $ theme-switch dark
  $ theme-switch light
  ```

  > IMPORTANT: For some CLI/TUI tools, I use rod, which can break automation scripts. To prevent this, set the NO_ROD environment variable to true before running any automation script.

- Test home-manager changes (dotfiles, user services) without a system switch

  ```sh
  $ nix build .#glegion && ./result/activate
  ```

  > NOTE: `home.packages` are installed by NixOS (`home-manager.useUserPackages = true`), so new packages still need a `nixos-rebuild`. The next system switch re-activates the same home-manager generation.

## Upgrating NixOS

Update inputs on `flake.nix`, then:

```sh
$ cd /home/<username>/.config/nix-config
$ nix flake update --recreate-lock-file
# update 1 single input
# $ nix flake update hyprland
$ sudo nixos-rebuild boot --flake .#gdesktop
```

## Development Workflow

- Setup a project with [nix-direnv](https://github.com/nix-community/nix-direnv)

  ```
  $ nix flake new -t github:nix-community/nix-direnv ./
  $ direnv allow
  # update flake.nix
  ```

## Troubleshooting

- Thunar doesn't open

```sh
killall -9 gvfsd-metadata && systemctl --user restart thunar-server
```

- Free disk space

```sh
# NOTE: these delete containers
podman system prune -a --volumes
docker system prune -a --volumes

uv cache clean
rm -rf ~/.cache/google-chrome/Default/Cache/*
pnpm store prune
npm cache clean --force
```

- Rustup `ld-wrapper.sh: No such file or directory` or linking errors after Nixpkgs update

  When updating `nixpkgs`, the Nix store path for `rustup` changes and older paths are garbage-collected. Any toolchains previously installed via `rustup` in `~/.rustup/toolchains` retain hardcoded references to the old `nix-support/ld-wrapper.sh` in their `gcc-ld/ld.lld` scripts, causing build failures when linking host binaries or proc macros.

  To fix, delete the cached toolchains so rustup / cargokit re-downloads and re-patches them on the next build:

  ```sh
  rm -rf ~/.rustup/toolchains
  ```

  Alternatively, repair existing toolchains in place without re-downloading targets:

  ```sh
  LD_WRAPPER="$(dirname "$(dirname "$(realpath "$(which rustup)")")")/nix-support/ld-wrapper.sh"
  find ~/.rustup/toolchains -name "ld.lld" -not -path "*-unwrapped*" -exec sed -i "s|/nix/store/.*-rustup-.*/nix-support/ld-wrapper.sh|$LD_WRAPPER|g" {} +
  ```

- Open WebUI returns `500 Internal Server Error` after an upgrade

  Check logs:

  ```sh
  journalctl -u open-webui.service -n 150 --no-pager
  ```

  Open WebUI 0.9.6 may corrupt `user.settings` during SQLite migration, causing a Pydantic `ValidationError` and HTTP 500 on sign-in.

  If old data is not needed, reset it:

  ```sh
  sudo systemctl stop open-webui.service open-webui-proxy.service open-webui-proxy.socket
  sudo rm -rf -- /var/lib/private/open-webui /var/lib/open-webui
  sudo systemctl start open-webui-proxy.socket
  ```

  **Warning:** Deletes Open WebUI users, chats, uploads, settings, and caches. Ollama models are unaffected.

  Reopen the site, wait about a minute for initialization, and hard-refresh if needed.

- Low CPU MHz on glegion after sleep

  ```
  # common Embedded Controller bug on AMD Ryzen laptops
  # shutdown, disconnect all cables and press power on button for 60s
  # connect to power and turn on

  # to prevent this, connect laptop to power before wake up
  ```

- Eval value of a nixos option

  ```sh
  $ nix eval .#nixosConfigurations.laptop.config.services.gnome.gcr-ssh-agent.enable
  ```

- Nvidia doesn't enter deep sleep

  ```sh
  # close any program listed in
  $ sudo lsof /dev/nvidia*

  # check if nvidia is deep sleep
  # D3cold is Deep Sleep
  $ watch -n 3 cat /sys/class/drm/card*/device/power_state
  ```

- Keyboard doesn't enter autosuspend

  ```
  $ grep -l "c104" /sys/bus/usb/devices/*/idProduct | sed 's|idProduct|power|'
  $ watch -n 0.5 "cat /sys/bus/usb/devices/3-1/power/runtime_status"
  ```

- Identify shutdown service timeout

  ```sh
  $ journalctl -b -1 | grep -i "timed out"
  ```

- Kdenlive doesn't render project
  Help > Reset Configuration...

- Some keybindings doesn't work

  ```sh
  $ uwsm finalize XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP
  ```

- Ruby `warning: It seems your ruby installation is missing ...`

  ```
  $ rm -rf ~/.gem/ruby/<YOUR_PREVIOUS_RUBY_VERSION>
  ```

- Galaxy Buds
  - Connecting
    - Disconnect the Galaxy Buds case from the power source
    - Close the Galaxy Buds case
    - Open GalaxyBudsClient (after pairing)
    - Open the Galaxy Buds case
    - Pair the Galaxy Buds (only required for the first time)
    - In GalaxyBudsClient click on 'connect'
    - Repeat the process until the Galaxy Buds connect via Bluetooth
    - Once connected via Bluetooth
  - Best audio profiles
    - Best audio output: High Fidelity Playback (A2DP Sink, codec AAC)
    - Worst output but allows input: Headset Head Unit (HSP/HFP, codec mSBC)

- Chrome like apps with blank screen or vanishing text on scroll

  Clear `GPUCache`, in `~/.config/google-chrome/ShaderCache`

  source: https://github.com/electron/electron/issues/40366
  source: https://discussion.fedoraproject.org/t/chromium-based-browsers-display-garbled-web-pages-after-mesa-is-updated/83438

- Slow zsh startup

  ```
  # print all zsh scripts that are being loaded
  $ exec -l zsh --sourcetrace
  ```

- Fix Virtual Machine Manager `network default is not active` error

  ```
  $ sudo virsh net-start default
  $ sudo virsh net-autostart default
  ```

- Fix [bootloader](https://nixos.wiki/wiki/Bootloader)

- Read and write NTFS partitions

  disable fast startup in windows

- Fix nfts partition

  ```
  $ sudo ntfsfix -d /dev/disk/by-uuid/2EAC625EAC622097

  # sudo ntfsfix -n /dev/sda2
  # sudo ntfsfix -d /dev/sda2 && sudo systemctl start mnt-storage.mount
  ```

- [Search a package version in nixpkgs](https://lazamar.co.uk/nix-versions/)

- Generate Nix fetcher calls from repository URLs

  ```sh
  $ nurl https://github.com/nix-community/patsh v0.2.0 2>/dev/null
  ```

- Inspect systemctl services

  ```sh
  $ systemctl cat --user swayidle.service
  ```

- Reload .desktop files

  ```sh
  $ nix shell nixpkgs#desktop-file-utils -c update-desktop-database -v ~/.local/share/applications
  ```

- No wifi device at startup

  ```
  $ nmcli r wifi on
  ```

- Sync Bluetooth for dualboot Linux and Windows

  ```
  # on windows, turn off `fast startup``
  # mount your disk with windows, then:
  $ sudo bt-dualboot --sync-all --backup
  ```

- No bluetooth device at startup

  ```
  $ sudo rfkill unblock bluetooth
  ```

- [Bluetooth sound glitches](https://wiki.archlinux.org/title/bluetooth_headset#Connecting_works,_but_there_are_sound_glitches_all_the_time)

- Clear /nix/store

  ```
  $ nix-collect-garbage -d
  $ sudo nix-collect-garbage -d
  $ nix-store --optimise
  ```

- [Delete nixos system profile](https://www.reddit.com/r/NixOS/comments/ekryty/help_deleting_old_profiles/)

  ```
  # delete everything on
  $ /nix/var/nix/profiles/system-profiles/*

  # Clear store and rebuild
  ```

- [Check packages size](https://nixos.wiki/wiki/Nix_command/path-info)

  ```
  $ nix path-info -rSh /run/current-system | sort -nk2
  ```

- Firefox doesnt load some websites

  Enable DNS over HTTPS

- [Wifi keeps connecting and disconnecting](https://unix.stackexchange.com/questions/588333/networkmanager-keeps-connecting-and-disconnecting-how-can-i-fix-this)

  Disable ipv6 connection.

  ```sh
  # run the following to disable ipv6
  $ sudo sysctl net.ipv6.conf.all.disable_ipv6=1
  ```

- Copy installed icons unicode

  `E8E4` is the unicode.

  ```
  $ echo -ne "\uE8E4" | xclip -selection clipboard
  $ echo -ne "\ue92a" | wl-copy
  ```

- Get key terminal code

  ```sh
  $ kitten show_key -m kitty
  $ kitty +kitten show_key
  $ showkey -a
  ```

- Get key actual name

  ```
  $ xev | awk -F'[ )]+' '/^KeyPress/ { a[NR+2] } NR in a { printf "%-3s %s\n", $5, $8 }'
  ```

- [Cannot add google account in gnome > online accounts](https://github.com/NixOS/nixpkgs/issues/32580)

  In gmail settings, enable IMAP

- Create udev rule

  ```sh
  # monitor uevent
  $ udevadm monitor --property

  # print devices ids (vendor, product, etc)
  $ lsusb

  # get env values
  $ udevadm info -q all -n /dev/input/eventX

  # get attr values
  $ udevadm info -n /dev/input/eventX --attribute-walk
  ```

## Resources

### Inspiration

- https://github.com/phenax/nixos-dotfiles
- https://gitlab.com/dwt1/dotfiles
- https://github.com/JorelAli/nixos
- https://github.com/nrdxp/nixflk/tree/template
- https://github.com/kampka/nix-packages
- https://github.com/sgraf812/.nixpkgs
- https://www.reddit.com/r/NixOS/comments/k7e9sg/newbie_desktop_nixos_setup_for_developer/

### To learn

- https://www.secjuice.com/wayland-vs-xorg/
- https://discourse.nixos.org/t/how-to-set-the-xdg-mime-default/3560
- https://awesomeopensource.com/projects/nixos

### Rice resources

- https://fonts.google.com/icons?icon.category=Android&icon.query=low&icon.size=24&icon.color=%23e3e3e3&icon.style=Rounded
- https://bennymeg.github.io/ngx-fluent-ui/
- https://fontawesome.com/cheatsheet
- https://fontdrop.info/
- https://coderwall.com/p/dedqca/argb-colors-in-android
- https://github.com/zodd18/Horizon
- https://www.iconfinder.com/search/?q=F028
- https://www.online-toolz.com/tools/text-unicode-entities-convertor.php
- https://www.reddit.com/r/firefox/comments/786dr7/how_do_i_identify_firefox_ui_elements/

### Others

- [Learn nix](https://nixcloud.io/tour/?id=3)
- https://nixos.wiki/wiki/Home_Manager
- https://superuser.com/questions/603528/how-to-get-the-current-monitor-resolution-or-monitor-name-lvds-vga1-etc
- https://nixos.org/manual/nix/stable/#use-as-a-interpreter
