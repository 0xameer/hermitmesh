{ config, pkgs, ... }:
let
  git-alias = pkgs.fetchFromGitHub {
    owner = "GitAlias";
    repo = "gitalias";
    rev = "38f82c9ff8d70032e21e61779846545df6986dba";
    sha256 = "sha256-0tRrf2YDk2jAnwLgP9KWGTGRUkRLZYPCvvqk7J09p0g=";
  };

  justPushIt = pkgs.writeShellScript "just-push-it" ''
    git=${config.programs.git.package}/bin/git
    symbolic_ref="$($git symbolic-ref -q HEAD)"
    upstream="$($git for-each-ref --format '%(upstream:short)' "$symbolic_ref")"
    if [[ -n "$upstream" ]]; then
      exec $git push
    else
      exec $git push -u "$($git remote | ${pkgs.fzf}/bin/fzf -1)" HEAD
    fi
  '';
  CiBranch = pkgs.writeShellScript "CiBranch" ''
            git=${config.programs.git.package}/bin/git
            BRANCH="$($git for-each-ref \
          --format='%(objectname) %(refname:short)' refs/heads \
          | awk "/^$(git rev-parse HEAD)/ {print \$2}"\
               )"
    echo $BRANCH

  '';
  # prs at refs/pull
in
{
  home.sessionVariables = { EDITOR = "vi"; };
  #    #"emacsclient -a " false " -nc "$@"; };
  programs.git = {
    package = pkgs.gitAndTools.gitFull;
    enable = true;
    # not sure if it should be a part of my worktree
    #hooks = { pre-commit = ../.git/hooks/pre-commit; };
    userName = "carnotweat";
    userEmail = "jasitis@gmail.com";
    #merge.conflictstyle = "diff3";
    #
    signing = {
      key = "C9290C2784FA98B480ABABB71FB20D8EE8067117";
      signByDefault = true;
    };
    delta = {
      enable = true;
      options = {
        navigate = true;
        side-by-side = true;
      };
    };

    extraConfig = {
      checkout.defaultRemote = "origin";
      color.ui = true;
      user.work.name = "xameer";
      user.work.email = "xameer@disroot.org";
      pager = {
        log = toString pkgs.less + "/bin/less";
        diff = toString pkgs.less + "/bin/less";
      };
      include.path = "${git-alias}/gitalias.txt";
      diff.colorMoved = "default";
      merge.conflictstyle = "diff3";
      config = { init.defaultBranch = "main"; };
    };

    aliases = {
      st = "status --short --branch";
      d = "diff";
      ds = "diff --staged";
      co = "checkout";
      p = "!${justPushIt}";
      cib = "!${CiBranch}";
    };
    # puts git config in xdg
    # can do different git config for different machines
    includes = [{ path = ./gitlocalconfig; }];
    # ignores = [
    #   "#"
    # ];
  };
}
