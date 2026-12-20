merge: secret-file-path: fn:
args@{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  base = fn args;
  addition = {
    home.file.".gitconfig".source =
      config.lib.file.mkOutOfStoreSymlink
        config.sops.templates."gitconfig".path;
    # fix race  condition with sops-nix activation script
    home.activation.sops-nix = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
      lib.mkForce ''
        domain="gui/$(id -u ${config.home.username})"
        label="$domain/org.nix-community.home.sops-nix"
        plist="${config.home.homeDirectory}/Library/LaunchAgents/org.nix-community.home.sops-nix.plist"

        major="$(/usr/bin/sw_vers --productVersion | /usr/bin/cut -d. -f1)"
        bootstrapped=0
        for _ in 1 2 3 4 5; do
          /bin/launchctl bootout "$label" >/dev/null 2>&1 || true
          if [[ "$major" -ge 26 ]]; then
            /bin/launchctl bootout --wait "$label" >/dev/null 2>&1 || true
          else
            /bin/sleep 1
          fi
          if /bin/launchctl bootstrap "$domain" "$plist"; then
            bootstrapped=1
            break
          fi
          /bin/sleep 1
        done
        if [[ "$bootstrapped" -ne 1 ]]; then
          echo "Failed to bootstrap $label after retries" >&2
          exit 1
        fi
      ''
    );

    sops = {
      age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
      defaultSopsFile = secret-file-path;
      defaultSopsFormat = "yaml";
      secrets = {
        "gitconfig/git_name" = { };
        "gitconfig/git_email" = { };
        "gitconfig/gpg_signing_key" = { };
      };
      templates."gitconfig".content = ''
        [user]
          name = ${config.sops.placeholder."gitconfig/git_name"}
          email = ${config.sops.placeholder."gitconfig/git_email"}
          signingkey = ${config.sops.placeholder."gitconfig/gpg_signing_key"}
        [commit]
          gpgsign = true
        [init]
          defaultBranch = main
        [url "ssh://git@github.com/"]
          insteadOf = https://github.com/
      '';
    };
  };
in
merge base addition
