{ pkgs, ... }:

{
  programs.yazi = {
    enable = true;

    flavors = {
      base16 = pkgs.fetchFromGitHub {
        owner = "matt-dong-123";
        repo = "base16.yazi";
        rev = "b02b7a80b59b9166b050a6a6dfd8769a81eab5e1";
        hash = "sha256-qfo2/GLS6+KaUI5r6qMt6rHLkBifi2WW3lqLtwkkK/c=";
      };
    };

    plugins = with pkgs.yaziPlugins; {
      compress = compress.overrideAttrs (
        final: prev: {
          src = pkgs.fetchFromGitHub {
            owner = "boydaihungst";
            repo = "compress.yazi";
            rev = "443a71f524c50c28ceadc7b1ba12395ba18ba199";
            hash = "sha256-GUZDTmAe8Ur47ko3KR6jQekOKIs+qNVe3yIqqkw6S5g=";
          };
        }
      );
    };

    keymap = {
      mgr.prepend_keymap = [
        {
          run = "plugin compress";
          on = [ "C" ];
          desc = "Archive selected files";
        }
      ];
    };

    settings = {
      mgr = {
        show_hidden = true;
        sort_dir_first = true;
      };
    };

    theme = {
      flavor = {
        dark = "base16";
        light = "base16";
      };

      indicator = {
        padding = {
          open = "█";
          close = "█";
        };
      };

      status = {
        overall = {
          bg = "black";
        };
        sep_left = {
          open = "";
          close = "";
        };
        sep_right = {
          open = "";
          close = "";
        };
      };
    };
  };
}
