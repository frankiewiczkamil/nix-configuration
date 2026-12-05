{
  hostname,
  primaryUser,
  profile-packages-factory ? { pkgs, pkgs-unstable }: [ ],
}:
{
  config,
  pkgs,
  pkgs-unstable,
  system,
  ...
}:

{
  environment.systemPackages =
    import ./darwin-packages.nix { inherit pkgs pkgs-unstable; }
    ++ profile-packages-factory { inherit pkgs pkgs-unstable; };
  home-manager.extraSpecialArgs = { inherit pkgs-unstable; };
  nix.settings.experimental-features = "nix-command flakes";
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
