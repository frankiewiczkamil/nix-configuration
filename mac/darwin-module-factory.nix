{
  hostname,
  primaryUser,
  profile-packages-factory ?
    {
      pkgs,
      pkgs-unstable,
      vicinae,
      system,
    }:
    [ ],
}:
{
  config,
  pkgs,
  pkgs-unstable,
  system,
  vicinae,
  ...
}:

{
  environment.systemPackages =
    import ./darwin-packages.nix { inherit pkgs pkgs-unstable; }
    ++ profile-packages-factory { inherit pkgs pkgs-unstable vicinae system; };
  home-manager.extraSpecialArgs = { inherit pkgs-unstable vicinae; };
  nix.settings = {
    experimental-features = "nix-command flakes";
    extra-substituters = [ "https://vicinae.cachix.org" ];
    extra-trusted-public-keys = [
      "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
    ];
  };
  networking.hostName = hostname;
  programs.zsh.enable = true;
  security.pam.services.sudo_local.touchIdAuth = true;
  system = {
    primaryUser = primaryUser;
    stateVersion = 5;
    activationScripts.postActivation.text = ''
      sudo -u ${config.system.primaryUser} /usr/bin/defaults -currentHost write -g AppleFontSmoothing -int 0
    '';
  };
}
