{ config, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    # sessionVariables = {
    #   SSH_AUTH_SOCK = "$(gpgconf --list-dirs agent-ssh-socket)";
    # };
    enableAutosuggestions = true;
    enableCompletion = true;
    #enableGlobalCompInit = false;
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      # keychain plugin
      plugins = [
        "tmux"
        "docker"
        "git-prompt"
        "docker-compose"
        "git"
        "sudo"
        "git-extras"
        "systemd"
        "dirhistory"
        "zsh-navigation-tools"
        "ssh-agent"
      ];
    };
    #fix me
    #                 eval "$(${pkgs.keychain}/bin/keychain --eval --quiet --noask --systemd ssh id_ed25519)"
    #     function updateNixpkgs () {
    #     nix-prefetch-git https://github.com/NixOS/nixpkgs.git "$1" > ~/.config/nixpkgs/.nixpkgs.json
    # }
    shellAliases = {
      mtmux = "tmux";
      emc = "emacsclient -c --socket-name /tmp/emacs1000/server";
      emcn = "emacsclient -nw -c --socket-name /tmp/emacs1000/server";
      glog = ''
        git log --date-order --pretty="format:%C(yellow)%h%Cblue%d%Creset %s %C(white) %an, %ar%Creset" '';
      glNoGraph = ''
         'git log --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr% C(auto)%an" "$@"'
        _gitLogLineToHash="echo {} | grep -o '[a-f0-9]\{7\}' | head -1"
          _viewGitLogLine="$_gitLogLineToHash | xargs -I % sh -c 'git show --color=always % | diff-so-fancy'"
      '';
    };

    # for zprofile

    profileExtra = ''
      if [ $TERM = tramp ];
      then
      unset RPROMPT
      unset RPS1
      PS1="$ "
      unsetopt zle
      unsetopt rcs
    '';
    #
    # also a place for fpath
    initExtra = ''

         function is_ssh(){
            if [ ! -z $SSH_CLIENT ]; then
              echo %{$fg[red]%}SSH-Session on $(hostname -s)%{$reset_color%}
            fi
         }
        if config.services.gpg-agent.enable then
        if [[ -z "$SSH_AUTH_SOCK" ]];
           then
        export SSH_AUTH_SOCK = "$(${config.programs.gpg.package}/bin/gpgconf --list-dirs agent-ssh-socket)"
           fi
        else
          RPS1='$(is_ssh) $(kubectx_prompt_info)'
          export EDITOR="nvim";
          export PATH="$PATH:$HOME/.krew/bin:$HOME/bin:$HOME/go/bin";
          source <(kubectl completion zsh)
          eval "$(direnv hook zsh)"
                function   pst() {
                ssh protos pst $1 | xclip -selection clipboard
                }
                function cd () {
                if [ "$1" = - ] || [ -z "$1" ] || [ -d "$1" ]; then
                  # normal cd
                  builtin cd "$@"
                elif command -v "$1" >/dev/null; then
                  # resolve commands and cd to the directory that contains them
                  local p="$(dirname "$(realpath "$(command -v "$1")")")"
                  # for nix store paths, go to derivation root instead of the bin directory
                  [[ "$p" =~ /nix/store/ ]] && p="$(cut -d "/" -f-4 <<< "$p")"
                  builtin cd "$p"
                elif [ -e "$1" ]; then
                  builtin cd "$(dirname "$@")"
                else
                  builtin cd "$@"
                fi
                }
                function mosh() {
            case $@ in
            hostname)
              command mosh bastion.domain.com -- bash -c 'echo "Bouncing via bastion..." && echo && ssh hostname.domain.com'
              ;;
            *)
              command mosh "$@"
              ;;
            esac
          }
                function _tmux()
                   {
                if [[ $# == 0 ]] && command tmux ls >& /dev/null; then
                    command tmux attach \; choose-tree -s
                else
                    command tmux "$@"
                fi
                    }

                     function  tmuxup(){tmux copy-mode -u}
                      zle -N tmuxup
                      bindkey '^[v' tmuxup
                     function _fzf_complete_git() {
                     _fzf_complete -- "$@" < <(
                      git --help -a | grep -E '^\s+' | awk '{print $1}'
                        )
                      }
                    function _fzf_comprun() {
                    local command=$1
                    shift

                    case "$command" in
                      tree)         find . -type d | fzf --preview 'tree -C {}' "$@";;
                      *)            fzf "$@" ;;
                    esac
                      }

                 function currency() (
                 amount=${"1:-1"}
      #            fromcurrency=${"2:-USD"}
      #            tocurrency=${"3:-EUR"}
      #                          rate=$(curl -s "https://api.exchangeratesapi.io/latest?base=$fromcurrency&symbols=$tocurrency"|jq ".rates.$tocurrency")
                               printf "$amount $fromcurrency: %.02f $tocurrency\n" $(($amount * $rate))
                 )

                 function gls() {
                  query="$1"
                  shift
                  glog --pickaxe-regex "-S$query" "$@"
                 }
                 function gitrecent() {
                 git for-each-ref --sort=-committerdate refs/heads/ \
                 --format="%(refname:short) - %(committerdate:relative)" | head -n 10
                 }
                 function listening() {
                 lsof -i -n -P | grep --color=auto \
                 --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox} TCP | \
                 grep --color=auto --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox} LISTEN
                 }
                function gpurge() {
                 git fetch -p && \
                 git branch -vv | grep ': gone]' | awk '{print $1}' | xargs git branch -D}
                 function fcoc_preview() {
                  local commit
                  commit=$( glNoGraph |
                  fzf --no-sort --reverse --tiebreak=index --no-multi \
                  --ansi --preview="$_viewGitLogLine" ) &&
                  git checkout $(echo "$commit" | sed "s/ .*//")
                 }
                function fshow_preview() {
                   glNoGraph |
                   fzf --no-sort --reverse --tiebreak=index --no-multi \
                   --ansi --preview="$_viewGitLogLine" \
                   --header "enter to view, alt-y to copy hash" \
                   --bind "enter:execute:$_viewGitLogLine   | less -R" \
                   --bind "alt-y:execute:$_gitLogLineToHash | xclip"
                }
                function git-fixup () {
                 git ll -n 20 | fzf | cut -f 1 | xargs git commit --no-verify --fixup
                }

                #function
                # Connect to the launched session

                 ${pkgs.kitty}/bin/kitty + complete setup zsh | source /dev/stdin
                 eval "$(jump shell)"
                 source ${pkgs.fzf}/share/fzf/completion.zsh
                 source ${pkgs.fzf}/share/fzf/key-bindings.zsh
                 eval $(thefuck --alias)

                 if [ -e /Users/xameer/.nix-profile/etc/profile.d/nix.sh ]; then . /Users/dbarroso/.nix-profile/etc/profile.d/nix.sh; fi # added by Nix installer
    '';
  };

}
