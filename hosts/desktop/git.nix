{ config, ... }:

let
  user = "vx";
  home = config.users.users.${user}.home;
  pubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGPSjJHXZLZoGUpCoEDKgSsLi5H/7kI6BEktxJENst5B dev@kthread.dev";
in
{
  programs.ssh = {
    extraConfig = ''
      Host github.com
          HostName github.com
          User git
          IdentityFile ~/.ssh/id_ed25519
          IdentitiesOnly yes
          KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512,sntrup761x25519-sha512@openssh.com
    '';
  };

  environment.etc."git/allowed_signers".text = "dev@kthread.dev ${pubkey}\n";

  environment.etc."git/hooks/prepare-commit-msg" = {
    mode = "0755";
    text = ''
      #!/bin/sh
      name=$(git config user.name)
      email=$(git config user.email)
      git interpret-trailers --in-place --if-exists addIfDifferent \
          --trailer "Signed-off-by: $name <$email>" "$1"
    '';
  };

  programs.git = {
    enable = true;
    config = {
      user = {
        name = "vx9k";
        email = "dev@kthread.dev";
        signingkey = "${home}/.ssh/id_ed25519.pub";
      };
      gpg.format = "ssh";
      gpg.ssh.allowedSignersFile = "/etc/git/allowed_signers";

      commit.gpgsign = true;
      tag = { gpgsign = true; forceSignAnnotated = true; };
      push = { gpgsign = "if-asked"; autoSetupRemote = true; };
      format.signOff = true;

      core = { hooksPath = "/etc/git/hooks"; autocrlf = "input"; };
      url."git@github.com:".insteadOf = "https://github.com/";

      init.defaultBranch = "main";
      pull.rebase = true;
      fetch = { prune = true; fsckObjects = true; };
      transfer.fsckObjects = true;
      receive.fsckObjects = true;
      rebase.autoStash = true;
      merge.conflictStyle = "zdiff3";
      diff.algorithm = "histogram";
    };
  };
}
