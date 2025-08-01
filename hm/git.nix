{ config, pkgs, ... }:
let
  git-users = {
    me = {
      name = "carnotweat";
      email = "jasitis@gmail.com";
      core = { sshCommand = "ssh -i ~/.ssh/id_rsa"; };

    };
    xameer = {
      name = "xameer";
      email = "xameer@disroot.org";
      core = { sshCommand = "ssh -i ~/.ssh/id_ed25519"; };

    };
  };
in
{
  # for sendemail
  # programs.mbsync.enable = true;
  # programs.msmtp.enable = true;
  programs.git = {
    enable = true;
    package = pkgs.gitAndTools.gitFull;
    userName = if git-users == "me" then "carnotweat" else "xameer";
    userEmail =
      if git-users == "me" then "jasitis@gmail.com" else "xameer@disroot.org";
    # try 0x1FB20D8EE8067117 and 0x26FCD5545D79C14B
    signing = {
      key = if git-users == "me" then "C9290C2784FA98B480ABABB71FB20D8EE8067117" else "26B10E0FEC48EE3080EA354226FCD5545D79C14B";
      signByDefault = true;
    };
    extraConfig = {
      sendemail = {
        smtpencryption = "ssl";
        smtpserver = "smtp.gmail.com";
        smtpuser = "jasitis@gmail.com";
        smtpserverport = 465;
      };
      init = { defaultBranch = "main"; };
      # if signing with ssh
      #gpg.format = "ssh";
      #gpg.ssh.allowedSignersFile = "~/.ssh/allowed_signers";
      core = {
        editor = config.home.sessionVariables.EDITOR;
        hooksPath = toString ../.git/hooks;
      };
      mergetool.nixfmt = {
        cmd = ''nixfmt --mergetool "$BASE" "$LOCAL" "$REMOTE" "$MERGED"'';
        trustExitCode = true;
      };
      #pull = { ff = "only"; };
      push = { autoSetupRemote = true; };
      url = { "git@github.com:" = { insteadOf = "https://github.com/"; }; };
      #diff.tool = "vimdiff";
      #difftool.prompt = false;

    };
    includes = [
      {
        condition = "gitdir:~/clone/dot/";
        contents.user = git-users.me;

      }

      {
        condition = "gitdir:~/sandbox/";
        contents.user = git-users.me;

      }

      {
        condition = "gitdir:~/clone/bakdot/";
        contents.user = git-users.me;

      }

      {
        condition = "gitdir:~/clone/lazy/";
        contents.user = git-users.xameer;

      }

    ];
    ignores = [ ".devenv*" ".direnv*" ];

  };

}
