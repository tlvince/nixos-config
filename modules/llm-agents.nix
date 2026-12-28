{
  jail-nix,
  pkgs,
  ...
}:
let
  jail = jail-nix.lib.init pkgs;
  piBase = with jail.combinators; [
    network
    no-new-session # Allow SIGWINCH for terminal resizing, TIOCSTI disabled
    wayland # Clipboard
    (try-readwrite (noescape "~/.config/pi"))
    (set-env "PI_CODING_AGENT_DIR" "/home/tlv/.config/pi")
    (set-env "PI_OFFLINE" "1")
    (set-env "PI_SKIP_VERSION_CHECK" "1")
    (set-env "PI_TELEMETRY" "0")
    (add-pkg-deps (
      with pkgs;
      [
        fd # find tool
        gitMinimal
        gnused
        nix
        ripgrep # grep tool
        which
        wl-clipboard
      ]
    ))
  ];
in
{
  environment.systemPackages = [
    (jail "opencode" pkgs.opencode (
      with jail.combinators;
      [
        mount-cwd
        network
        no-new-session # Allow SIGWINCH for terminal resizing, TIOCSTI disabled
        (fwd-env "XDG_CACHE_HOME")
        (fwd-env "XDG_CONFIG_HOME")
        (fwd-env "XDG_DATA_HOME")
        (fwd-env "XDG_STATE_HOME")
        (try-readwrite (noescape "~/.cache/opencode"))
        (try-readwrite (noescape "~/.config/opencode"))
        (try-readwrite (noescape "~/.local/share/opencode"))
        (try-readwrite (noescape "~/.local/state/opencode"))
        (set-env "OPENCODE_DISABLE_AUTOUPDATE" "true")
        (set-env "OPENCODE_DISABLE_DEFAULT_PLUGINS" "true")
        (set-env "OPENCODE_DISABLE_LSP_DOWNLOAD" "true")
        (add-pkg-deps (
          with pkgs;
          [
            gitMinimal
            less
            ripgrep
          ]
        ))
      ]
    ))
    (jail "pi" pkgs.pi-coding-agent (with jail.combinators; [ mount-cwd ] ++ piBase))
    (jail "ep" pkgs.pi-coding-agent (
      with jail.combinators;
      piBase
      ++ [
        (tmpfs (noescape "~/.config/pi/sessions"))
        (add-runtime ''
          EP_TMP_DIR=$(mktemp -d /tmp/ep.XXXXXX)
          cd "$EP_TMP_DIR"
        '')
        mount-cwd
        (add-cleanup ''
          rm -rf "''${EP_TMP_DIR:?}"
        '')
      ]
    ))
  ];
}
