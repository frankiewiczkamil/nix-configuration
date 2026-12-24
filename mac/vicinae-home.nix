{ ... }:
{
  programs.vicinae = {
    enable = true;
    # Uses Vicinae's flake package (cached via vicinae.cachix.org).
    launchd.enable = true; # start `vicinae server` on login (macOS)
    settings = {
      # Global shortcut bound by Vicinae itself (no skhd / macOS System Settings needed).
      # Opens the built-in Clipboard History entrypoint on Cmd+Shift+V.
      providers.clipboard.entrypoints.history.shortcut = "cmd+shift+v";

      # Press Return in clipboard history to paste directly instead of just copying.
      providers.clipboard.entrypoints.history.preferences.defaultAction = "paste";
    };
  };
}
