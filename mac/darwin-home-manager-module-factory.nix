{
  nixvim,
  nix-index,
  sops-nix,
  vicinae,
}:
{
  user-name,
  home-config,
  extra-imports ? [ ],
}:
{
  users.users.${user-name}.home = /Users/${user-name};
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";

    users.${user-name} = {
      imports = [
        nixvim
        nix-index
        home-config
        sops-nix.homeManagerModules.sops
        vicinae
      ]
      ++ extra-imports;
    };
  };
}
