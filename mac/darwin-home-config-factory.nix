{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  home-programs = import ../common/home/home-programs.nix {
    inherit pkgs pkgs-unstable;
  };
  zed-config = import ../common/home/programs/zed.nix pkgs-unstable;
in
{
  home = {
    packages = import ../common/home/home-packages.nix { inherit pkgs pkgs-unstable; } ++ [
      pkgs.pinentry_mac
    ];
    file = {
      ".gnupg/gpg-agent.conf".text = ''
        default-cache-ttl 86400 # 1 day
        default-cache-ttl-ssh 86400
        max-cache-ttl 604800 # 1 week
        max-cache-ttl-ssh 604800
        pinentry-program ${pkgs.pinentry_mac}/bin/pinentry-mac
      '';
    };
    sessionVariables = {
      EDITOR = "nvim";
    };
  };

  programs = home-programs // {
    ghostty = {
      enable = true;
      package = pkgs.ghostty-bin;
      settings = {
        macos-option-as-alt = "left";
        theme = "light:Monokai Pro Light,dark:Monokai Pro";
        confirm-close-surface = false;
        copy-on-select = "clipboard";
        clipboard-read = "allow";
        quick-terminal-position = "top";
        quick-terminal-autohide = true;
        scrollback-limit-bytes = "unlimited";
        scrollback-compression = true;
        keybind = [
          "global:cmd+grave_accent=toggle_quick_terminal"
        ];
      };
    };
    gpg.enable = true;
    zed-editor = zed-config;
  };
  launchd.agents.keyboard-mapping = import ./keyboard-mapping.nix;
}
