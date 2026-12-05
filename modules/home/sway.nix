{
  config,
  pkgs,
  lib,
  isNixOS,
  ...
}:

let
  scripts = pkgs.callPackage ./scripts.nix { inherit config isNixOS; };

  grimshot = lib.getExe pkgs.sway-contrib.grimshot;
  ifne = lib.getExe' pkgs.moreutils "ifne";
  screenshot-proc = lib.getExe scripts.screenshot-proc;
  swaylock = if isNixOS then lib.getExe pkgs.swaylock else "/usr/bin/swaylock";
  swaymsg = if isNixOS then lib.getExe' pkgs.sway "swaymsg" else "/usr/bin/swaymsg";
  uwsm = if isNixOS then lib.getExe pkgs.uwsm else "/usr/bin/uwsm";

  lock = "${swaylock} -f";
in
{
  wayland.windowManager.sway = {
    enable = true;
    package = null;
    systemd.enable = false;

    config = rec {
      menu = "${uwsm} app -- $(${pkgs.dmenu}/bin/dmenu_path | ${pkgs.wmenu}/bin/wmenu)";
      modifier = "Mod4";
      startup = [ { command = "${uwsm} finalize"; } ];
      terminal = "${pkgs.foot}/bin/footclient";
      fonts.size = 11.0;
      output."*".bg = "${config.stylix.image} fill";

      assigns = {
        "workspace number 2" = [ { app_id = "firefox"; } ];
        "workspace number 3" = [ { app_id = "vesktop"; } ];
      };

      colors = with config.lib.stylix.colors.withHashtag; {
        background = base07;

        focused = {
          border = base05;
          background = base0D;
          text = base00;
          indicator = base0D;
          childBorder = base0D;
        };

        focusedInactive = {
          border = base01;
          background = base01;
          text = base05;
          indicator = base03;
          childBorder = base01;
        };

        placeholder = {
          border = base00;
          background = base00;
          text = base05;
          indicator = base00;
          childBorder = base00;
        };

        unfocused = {
          border = base01;
          background = base00;
          text = base05;
          indicator = base01;
          childBorder = base01;
        };

        urgent = {
          border = base08;
          background = base08;
          text = base00;
          indicator = base08;
          childBorder = base08;
        };
      };

      gaps = {
        inner = 4;
        outer = 2;
      };

      input = {
        "type:keyboard" = with config.home.keyboard; {
          repeat_delay = "200";
          repeat_rate = "25";
          xkb_layout = layout;
          xkb_options = lib.concatStringsSep ";" options;
        };

        "type:pointer" = {
          pointer_accel = "-0.05";
          accel_profile = "flat";
        };
      };

      keybindings = lib.mkOptionDefault {
        "${modifier}+0" = null;
        "${modifier}+Shift+0" = null;
        "${modifier}+Shift+q" = null;
        "${modifier}+q" = "kill";
        "${modifier}+e" = "exec ${terminal} ${lib.getExe pkgs.yazi}";
        "${modifier}+Shift+e" = "exec ${lib.getExe scripts.wmenu-powermenu}";
        "${modifier}+v" = ''
          exec ${terminal} \
            -o "main.pad=0x0" \
            -o "colors-${config.stylix.polarity}.alpha=1" \
            -a "bemenu_cliphist" \
            ${lib.getExe scripts.bemenu-cliphist}
        '';
        "Print" = "exec ${lib.getExe pkgs.grim} - | ${ifne} ${screenshot-proc}";
        "Alt+v" = "exec ${grimshot} save active - | ${ifne} ${screenshot-proc}";
        "Alt+Ctrl+c" = "exec ${grimshot} save area - | ${ifne} ${screenshot-proc}";
        "--locked XF86AudioMute" = "exec wpctl set-mute @DEFAULT_SINK@ toggle";
        "--locked XF86AudioMicMute" = "exec wpctl set-mute @DEFAULT_SOURCE@ toggle";
        "--locked XF86AudioLowerVolume" = "exec wpctl set-volume @DEFAULT_SINK@ 5%-";
        "--locked XF86AudioRaiseVolume" = "exec wpctl set-volume @DEFAULT_SINK@ 5%+";
        "--locked XF86AudioPlay" = "exec playerctl play-pause";
        "--locked XF86AudioPause" = "exec playerctl play-pause";
        "--locked XF86AudioPrev" = "exec playerctl previous";
        "--locked XF86AudioNext" = "exec playerctl next";
        "--locked XF86AudioStop" = "exec playerctl stop";
      };

      window = {
        titlebar = false;

        commands = [
          {
            criteria.app_id = "termfilechooser";
            command = builtins.concatStringsSep ", " [
              "floating enable"
              "sticky enable"
              "border pixel 1px"
              "resize set 77ppt 77ppt"
              "move position center"
            ];
          }
          {
            criteria.app_id = "bemenu_cliphist";
            command = builtins.concatStringsSep ", " [
              "floating enable"
              "sticky enable"
              "border pixel 1px"
              "resize set 800px 600px"
              "move position center"
              # "resize set 100ppt 100px"
              # "move window to position 0 100ppt"
              # "move up 100px"
            ];
          }
          {
            criteria = {
              app_id = "firefox";
              title = "^ピクチャーインピクチャー$";
            };
            command = builtins.concatStringsSep ", " [
              "floating enable"
              "sticky enable"
              "border none"
            ];
          }
        ];
      };

      bars = [
        {
          position = "top";
          statusCommand = "${lib.getExe pkgs.i3status-rust} config-default.toml";
          trayOutput = "none";
          trayPadding = 0;
          fonts.size = 11.0;
          extraConfig = "height 22";

          colors = with config.lib.stylix.colors.withHashtag; {
            background = base00;
            separator = base01;
            statusline = base04;

            activeWorkspace = {
              background = base03;
              border = base03;
              text = base00;
            };

            bindingMode = {
              background = base0A;
              border = base0A;
              text = base00;
            };

            focusedWorkspace = {
              background = base0D;
              border = base0D;
              text = base00;
            };

            inactiveWorkspace = {
              background = base00;
              border = base00;
              text = base05;
            };

            urgentWorkspace = {
              background = base08;
              border = base08;
              text = base00;
            };
          };
        }
      ];
    };
  };

  programs.swaylock = {
    enable = true;
    settings.color = "000000";
  };

  services = {
    sway-audio-idle.enable = true;

    autotiling = {
      enable = true;
      package = pkgs.autotiling-rs;
    };

    swayidle = {
      enable = true;

      events = {
        before-sleep = lock;
        lock = lock;
      };

      timeouts = [
        {
          timeout = 300;
          command = lock;
        }
        {
          timeout = 600;
          command = "${swaymsg} \"output * power off\"";
          resumeCommand = "${swaymsg} \"output * power on\"";
        }
      ];
    };
  };
}
