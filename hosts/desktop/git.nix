{ config, lib, ... }:

let
  user = "vx";
  home = config.users.users.${user}.home;
  email = "dev@kthread.dev";
  pubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGPSjJHXZLZoGUpCoEDKgSsLi5H/7kI6BEktxJENst5B ${email}";

  hooks = [
    "applypatch-msg"
    "commit-msg"
    "post-applypatch"
    "post-checkout"
    "post-commit"
    "post-merge"
    "post-rewrite"
    "pre-applypatch"
    "pre-commit"
    "pre-merge-commit"
    "pre-push"
    "pre-rebase"
    "prepare-commit-msg"
  ];

  signoff = ''
    git interpret-trailers --in-place --if-exists addIfDifferent \
        --trailer "Signed-off-by: $(git config user.name) <$(git config user.email)>" "$1"
  '';

  mkHook = name: {
    mode = "0755";
    text = ''
      #!/bin/sh
      ${lib.optionalString (name == "prepare-commit-msg") signoff}
      hook="$(git rev-parse --git-common-dir)/hooks/${name}"
      [ -x "$hook" ] || exit 0
      exec "$hook" "$@"
    '';
  };
in
{
  programs.ssh.extraConfig = ''
    Host github.com
        HostName github.com
        User git
        IdentityFile ~/.ssh/id_ed25519
        IdentitiesOnly yes
        KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512,sntrup761x25519-sha512@openssh.com
  '';

  environment.etc = {
    "git/allowed_signers".text = "${email} ${pubkey}\n";
  }
  // lib.genAttrs' hooks (name: lib.nameValuePair "git/hooks/${name}" (mkHook name));

  programs.git = {
    enable = true;
    config = {
      user = {
        name = "vx9k";
        inherit email;
        signingkey = "${home}/.ssh/id_ed25519.pub";
      };

      gpg = {
        format = "ssh";
        ssh.allowedSignersFile = "/etc/git/allowed_signers";
      };

      commit.gpgsign = true;
      tag = {
        gpgsign = true;
        forceSignAnnotated = true;
      };
      push = {
        gpgsign = "if-asked";
        autoSetupRemote = true;
      };
      format.signOff = true;

      core = {
        hooksPath = "/etc/git/hooks";
        autocrlf = "input";
      };
      url."git@github.com:".insteadOf = "https://github.com/";

      init.defaultBranch = "main";
      pull.rebase = true;
      rebase.autoStash = true;
      merge.conflictStyle = "zdiff3";
      diff.algorithm = "histogram";

      fetch = {
        prune = true;
        fsckObjects = true;
      };
      transfer.fsckObjects = true;
      receive.fsckObjects = true;
    };
  };
}
