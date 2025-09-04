{ config, pkgs, ... }:

{
  #                                           . "/etc/profiles/per-user/xameer/etc/profile.d/hm-session-vars.sh"
  home.packages = with pkgs; [ jump busybox ];
  programs.zsh = {
    enable = true;
    # sessionVariables = {
    #   SSH_AUTH_SOCK = "$(gpgconf --list-dirs agent-ssh-socket)";
    # };
    sessionVariables = { EDITOR = "emacs"; };
    enableAutosuggestions = true;
    enableCompletion = true;
    #enableGlobalCompInit = false;
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      # keychain plugin
      plugins = [
        "tmux"
        # "docker"
        "git-prompt"
        #"docker-compose"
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
    # warn no my- pattern here
    shellAliases = {
      glog = ''
        git log --date-order --pretty="format:%C(yellow)%h%Cblue%d%Creset %s %C(white) %an, %ar%Creset" '';

    };
    profileExtra = ''
      if [ $TERM = tramp ];
      then
      unset RPROMPT
      unset RPS1
      PS1="$ "
      unsetopt rcs
      unsetopt zle
    '';
    # envExtra = "\n";
    initExtra = ''
       ## Prompt stuff emacsclient shouldn't be used on a remote connection
       if [ "$SSH_CONNECTION" ]; then
       PROMPT='%F{%(!.red.green)}%n%f@%F{yellow}%m%f:%B%F{blue}%~%b%f> '
       else
       PROMPT='%F{%(!.red.green)}%n%f:%B%F{blue}%~%b%f> '
       fi
       RPROMPT='[%D %T]'
                                           my-fzf_complete_git () {
                                           fzf_complete -- "$@" < <(
                                            git --help -a | grep -E '^\s+' | awk '{print $1}'
                                              )
                                           }
            															 my-ssh () {
                        										if [ ! -z $SSH_CLIENT ]; then
                         										 echo SSH-Session on $(hostname -s)
                        											 fi
      																			}
                        								  my-tmux ()
                                           {
                                        if [[ $# == 0 ]] && command tmux ls >& /dev/null; then
                                            command tmux attach \; choose-tree -s
                                        else
                                            command tmux "$@"
                                        fi
                                            }

                                            my-fzf_comprun () {
                                            local command=$1
                                            shift

                                            case "$command" in
                                              tree)         find . -type d | fzf --preview 'tree -C {}' "$@";;
                                              *)            fzf "$@" ;;
                                            esac
                                              }



                                         my-gls () {
                                          query="$1"
                                          shift
                                          glog --pickaxe-regex "-S$query" "$@"
                                         }
                                         my-gitrecent () {
                                         git for-each-ref --sort=-committerdate refs/heads/ \
                                         --format="%(refname:short) - %(committerdate:relative)" | head -n 10
                                         }
                                         my-listening () {
                                         lsof -i -n -P | grep --color=auto \
                                         --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox} TCP | \
                                         grep --color=auto --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox} LISTEN
                                         }
                                        my-gpurge () {
                                         git fetch -p && \
                                         git branch -vv | grep ': gone]' | awk '{print $1}' | xargs git branch -D}


                              						 	 my-cd () {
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
                                      # try on test repo 1st
                                        my-git-fixup () {
                                         git pull -n 20 | fzf | cut -f 1 | xargs git commit --no-verify --fixup
                                        }

                                        # kitty functions
                                        my-work () {
                                           export PROJECT_DIR=$1
                                           kitty --session ~/.session.conf
                                        }

                                          ${pkgs.kitty}/bin/kitty + complete setup zsh | source /dev/stdin
                                                      eval "$(jump shell)"
                                                      source ${pkgs.fzf}/share/fzf/completion.zsh
                                                      source ${pkgs.fzf}/share/fzf/key-bindings.zsh

    '';
  };
}
