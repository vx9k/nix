{ lib, pkgs, ... }:

let
  # Nushell has no NixOS module for zoxide, so generate its init script as a
  # vendor autoload file.
  zoxideNushell = pkgs.runCommand "zoxide-nushell" { } ''
    mkdir -p $out/share/nushell/vendor/autoload
    ${lib.getExe pkgs.zoxide} init nushell > $out/share/nushell/vendor/autoload/40-zoxide.nu
  '';
in
{
  users.users.vx.shell = pkgs.nushell;

  programs = {
    nushell = {
      enable = true;

      # The core plugins documented at https://www.nushell.sh/book/plugins.html
      plugins = with pkgs.nushellPlugins; [
        formats
        gstat
        polars
        query
      ];

      interactiveShellInit = ''
        # nu doesn't read /etc/profile, so add this for shells started outside
        # the graphical session too.
        $env.PATH = (
          $env.PATH | split row (char esep)
          | prepend ($nu.home-dir | path join ".local" "bin")
          | uniq
        )

        $env.config.show_banner = false
        $env.config.buffer_editor = "nvim"
        $env.config.rm.always_trash = true
        $env.config.footer_mode = "auto"

        $env.config.history = {
          file_format: sqlite
          max_size: 1_000_000
          sync_on_enter: true
          isolation: true
        }

        # The default menus hard-code green and yellow; use attributes instead
        # so they follow the terminal's palette.
        $env.config.menus = (
          $env.config.menus | each {|menu|
            $menu | upsert style {
              text: { attr: n }
              selected_text: { attr: r }
              description_text: { attr: d }
              match_text: { attr: u }
              selected_match_text: { attr: ur }
            }
          }
        )

        $env.config.completions.algorithm = "fuzzy"
        $env.config.completions.case_sensitive = false

        # https://www.nushell.sh/cookbook/external_completers.html
        $env.CARAPACE_LENIENT = 1
        $env.config.completions.external.completer = {|place|
          ${lib.getExe pkgs.carapace} $place.command.0 nushell ...$place.command | from json
        }

        alias ll = ls -l
        alias la = ls -a
        alias lla = ls -la
        alias g = git
        alias v = nvim

        # Rebuild this machine from the repo, e.g. `rebuild` or `rebuild boot`
        def rebuild [action: string = "switch"] {
          sudo nixos-rebuild $action --flake ~/.nixos
        }
      '';
    };

    bash = {
      # Autosuggestions, syntax highlighting and a better line editor
      blesh.enable = true;

      shellAliases = {
        ll = "eza -l --git --group-directories-first";
        la = "eza -la --git --group-directories-first";
        lt = "eza --tree --level=2";
        g = "git";
        v = "nvim";
      };

      interactiveShellInit = ''
        HISTCONTROL=ignoreboth:erasedups
        HISTSIZE=100000
        HISTFILESIZE=100000
        shopt -s histappend autocd cdspell checkwinsize globstar
      '';
    };

    fzf = {
      keybindings = true;
      fuzzyCompletion = true;
    };

    # These hook into both bash and nushell
    starship.enable = true;
    direnv.enable = true;

    # Bash only; nushell gets it from the autoload above
    zoxide.enable = true;
  };

  environment = {
    # Adds ~/.local/bin to the login environment, so the whole session sees it
    localBinInPath = true;
    shells = [ pkgs.nushell ];
    systemPackages = [
      pkgs.carapace
      zoxideNushell
    ];
  };
}
