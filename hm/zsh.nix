{ config, pkgs, ... }:

{
  #                                           . "/etc/profiles/per-user/xameer/etc/profile.d/hm-session-vars.sh"
  home.packages = with pkgs; [ jump busybox ];
  programs.zsh = {
    enable = true;
    #enableVteIntegration = true;
    # sessionVariables = {
    #   SSH_AUTH_SOCK = "$(gpgconf --list-dirs agent-ssh-socket)";
    # };
    sessionVariables = {
      EDITOR = "emacs";
      # SSL_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
      # CURL_CA_BUNDLE = "/etc/ssl/certs/ca-bundle.crt";
      # GIT_SSL_CAINFO = "/etc/ssl/certs/ca-bundle.crt";
      # NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
    };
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
    initContent = ''
      # >>> mamba initialize >>>
      # !! Contents within this block are managed by 'mamba init' !!
      export MAMBA_EXE='/nix/store/2ah0q17aw06rd8qddv4ismvgvq9hhk7w-micromamba-1.5.8/bin/micromamba';
      export MAMBA_ROOT_PREFIX='/home/xameer/micromamba';
      __mamba_setup="$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
      if [ $? -eq 0 ]; then
          eval "$__mamba_setup"
      else
          alias micromamba="$MAMBA_EXE"  # Fallback on help from mamba activate
      fi
      unset __mamba_setup
      # <<< mamba initialize <<<
    '';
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
      # Launch GPU app on NVIDIA if desired
       alias on_nvidia='__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia'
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
