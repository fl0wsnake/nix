PROFILE_EPHEMERAL="$SYNC/Data/.config/.profile"
if [[ -e "$PROFILE_EPHEMERAL" ]]; then
  . "$PROFILE_EPHEMERAL";
fi

function set_terminal_title() {
  echo -en "\e]2;$(sed s@^$HOME@~@ <<<$PWD)" # it had \a at the end on the Internet where I found it
}
autoload -U add-zsh-hook && add-zsh-hook precmd set_terminal_title

# OPTIONS
setopt NOHISTEXPAND AUTOCD NO_HUP GLOB_DOTS
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY

alias a='file="$(~/.config/scripts/fuzzy-home)" && nnn "$file" && . "$NNN_TMPFILE"'
alias F='file="$(~/.config/scripts/fuzzy-ignored)" && nnn "$file" && . "$NNN_TMPFILE"'
alias f='file="$(~/.config/scripts/fuzzy)" && nnn "$file" && . "$NNN_TMPFILE"'

# Bookmarks
alias D="cd $RICE"
alias W="cd ~/WS"

# alias gemini='gemini -r'
# alias j='jj'
# alias jd='jj diff'
# alias jdd='jj diff -s'
# alias jddd='jj diff --stat'
# alias je='jj edit'
# alias jf='jj git fetch'
# alias ji='jj git init --colocate'
# alias jl='jj log'
# alias jla="jj log -r 'all()'"
# alias jn='jj new'
# alias jo='jj op log'
# alias jop='jj op log'
# alias jp='jj git push'
# alias jr='jj rebase'
# alias js='jj status'
alias PATH="echo $PATH | sed 's/:/\n/g' | fzf"
alias R='cd $(git rev-parse --show-toplevel)'
alias T=/tmp
alias TR="$HOME/.local/share/Trash/files"
alias adbi='adb wait-for-device && adb install'
alias ba="bun add"
alias bag="bun add -g --ignore-scripts"
alias bl="bun list"
alias blg="bun list -g"
alias bootfix='NIXOS_INSTALL_BOOTLOADER=1 /run/current-system/bin/switch-to-configuration boot'
alias br="bun remove"
alias brg="bun remove -g"
alias c=wl-copy
alias ca=calc
alias clip="clipman pick --print0 --tool=CUSTOM --tool-args=\"fzf --prompt 'pick > ' --bind 'tab:up' --cycle --read0\""
alias colorpick-name='sleep 1; hyprpicker -n | xargs pastel format name'
alias colorpick="while true; do sleep 1; hyprpicker -n || break; done"
alias cp='rsync -aP --info=progress2 --timeout=300'
alias crawl='wget -r -l inf -k -p -N -e robots=off --user-agent="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/58.0.3029.110 Safari/537.3"'
alias cx='codex'
alias cxr='codex resume'
alias d=dict
alias dd='nix why-depends /run/current-system nixpkgs#'
alias dea='direnv allow'
alias dei='echo "watch_file ./shell.nix\nuse nix"> .envrc; direnv allow'
alias der='direnv reload'
alias df='df -h'
alias diff='diff -r'
alias dl='nix profile list | grep'
alias dq='nix-env -qaP | grep'
alias dr="sudo nixos-rebuild switch --upgrade"
alias drb="dr && reboot"
alias drs="dr && shutdown now"
alias dru="(cd ~/.config/nixos-rice/nixos && nix flake update stable && nix flake update nixpkgs-unstable && sudo nixos-rebuild switch --upgrade)"
alias dt="nix profile list --json | jq '.elements | keys[]' | xargs nix profile remove; nix-store --gc"
alias du='du -h'
alias dun='nix-env --uninstall'
alias dus='du -h * | sort -h'
alias e='nvim-session-socket'
alias es='wl-paste | espeak --stdin'
alias ewwd='killall -r eww; eww daemon; eww open bar; eww logs'
alias fatcheck="find . -type d -print0 | xargs -0 -I D python3 -c \"import os,math; d='D'; s=sum(math.ceil(len(f)/13) for f in os.listdir(d) if os.path.isfile(os.path.join(d, f))); if s > 65536: print(d)\" 2>/dev/null" # FAT32 errors if ls_wc*filename_length/13>2^16
alias fdisk='sudo fdisk -l'
alias font='fc-list'
alias g="git log --graph --oneline --date-order --color=always --all"
alias ga='git add -A'
alias gb='git branch'
alias gbd='git branch --delete'
alias gc='git commit -v'
alias gca='git commit --amend --no-edit'
alias gcl='git clone --recurse-submodules -j8'
alias gcle="git clean -fd"
alias gd='git diff HEAD'
alias gds='git diff --staged'
alias gfr='git fetch --refetch'
alias ggu='git remote get-url origin'
alias gi='git init'
alias gjj="git for-each-ref --format='delete %(refname)' refs/jj/ | git update-ref --stdin"
alias gl="git log --graph --oneline --date-order --color=always --all --reflog"
alias glp='git -c pager.log=delta log -p --'
alias gma='git merge --abort'
alias gms='git merge --squash'
alias gop='xdg-open $(git remote get-url origin)'
alias gp='git push -u'
alias gparted='sudo -E gparted'
alias gq='git rebase -i'
alias gr="git reset" # for simple unstage all
alias grb='git rebase -i'
alias grba='git rebase --abort'
alias grbx='git rebase -X ours'
alias gre='git restore -s HEAD'
alias grep='grep --color'
alias grh='git reset --hard'
alias grl="git reflog --date=relative"
alias grm='git rm --cached'
alias grs="git reset --soft"
alias gs='git status -s'
alias gst='git stash -k'
alias gstc='git stash clear'
alias gstp='git stash pop'
alias gsu='git remote set-url origin'
alias gt='git checkout'
alias gur='git update-ref --no-deref HEAD'
alias gw='git switch'
alias gwd='git switch --detach'
alias gwm='git switch --merge'
alias h='herdr'
alias hi="$EDITOR $HISTFILE"
alias jcl='journalctl --since today --reverse'
alias jr='just run'
alias kat='killall -15 -r'
alias lc='losslesscut'
alias lg='lazygit'
alias lgf='lazygit -f'
alias ln='ln -sT'
alias ls='ls --color=always -A'
alias lsblk='lsblk -f'
alias md="mkdir -p"
alias mem="ps -eo comm,rss --no-headers | awk '{a[\$1]+=\$2} END {for (i in a) printf \"%.f\t%s\n\", a[i]/1024, i}' | sort -rn | head -n 20"
alias mkdir='mkdir -p'
alias n='nmcli'
alias nf='nix flake'
alias ns="nix-shell --run zsh"
alias nu='nix flake update'
alias o=xdg-open
alias oc='opencode'
alias ocm='opencode mini'
alias ocr='opencode-mini-resume'
alias p=wl-paste
alias pg='pgrep -fal'
alias pir='pi -r'
alias pk='pkill -fc'
alias pkill='pkill -c'
alias rsync-mtp='rsync -aP --no-perms --no-owner --no-group'
alias rsync='rsync -aP'
alias scl='systemctl --user'
alias scp='scp -r' # follow dirs and symlinks
alias sdn='shutdown now'
alias se="sudo -e"
alias t=touch
alias transr='trans :ru'
alias transu='trans :uk'
alias trash='trash -v'
alias tz='sudo timedatectl set-timezone "$(curl https://ipinfo.io/timezone)"'
alias usenix="echo use nix>.envrc && direnv allow"
alias wi='nmcli d wifi'
alias win-abort='sudo efibootmgr -N'
alias win="sudo efibootmgr -n \$(sudo efibootmgr -v | grep -Po '(?<=Boot).*(?=\* Windows Boot Manager)')"
alias wir='nmcli d wifi rescan'
alias x="$NNN_COMM"
alias xd='xdg-mime query default'
alias xq='xdg-mime query filetype'
alias yt403='yt-dlp --extractor-args "youtube:player_client=android"' # breaks through 403
alias yt='yt-dlp -N 8 --downloader aria2c --yes-playlist'
alias zb='zig build --prominent-compile-errors --summary none -Doptimize=Debug'
alias zf='zig fetch --save git+'
alias zr='zig build --summary none -freference-trace=7 -Doptimize=Debug run -- '
alias zt='zig build --summary none -freference-trace=7 -Doptimize=Debug test -- '

. ~/.config/zsh/modules/keymaps
. ~/.config/zsh/modules/expand-dots

# `^` for `ctrl`, `^[` for `alt`
bindkey "^[h" edit-history       # a-h
bindkey "^[m" man-command        # a-m
bindkey "^[c" yank-line          # a-c
bindkey "^[s" toggle-sudo-prefix # a-s
bindkey "^[e" edit-command-line  # a-e
bindkey '^[z' zshrc-edit         # a-z
bindkey '^[x' explorer           # a-x
bindkey ' ' expand-alias
bindkey '^[[13;2u' insert-cr

# WIDGETS FOR BASH STANDARD BINDINGS
bindkey '^[.' insert-last-word
bindkey '^n' down-history
bindkey '^p' up-history
bindkey '^[[Z' reverse-menu-complete # shift-tab
bindkey '^@' forward-word            # ctrl-space
bindkey '^f' end-of-line
bindkey '^H' backward-kill-word # ctrl-backspace
bindkey '^[[3;5~' kill-word     # ctrl-del
bindkey '^[[1;5C' forward-word  # right
bindkey '^[[1;5D' backward-word # left
bindkey '^?' backward-delete-char

# COMMANDS
pi() {
  local -a args
  args=( "$@" )
  local arg next
  local -i i=1 add_nbt=1

  case ${args[1]-} in
    install|remove|uninstall|update|list|config|auth|mcp)
      command pi "$@"
      return ;;
    --help|-h|--version|-v|--list-models)
      add_nbt=0 ;;
  esac

  while (( i <= $#args )); do
    arg=${args[i]}
    case $arg in
      --)
        if (( i < $#args )); then
          print -u2 -- 'pi: positional arguments are disabled; pass options or a pi subcommand'
          return 2
        fi
        break ;;
      --provider|--model|--api-key|--system-prompt|--append-system-prompt|--name|-n|\
      --session|--session-id|--fork|--session-dir|--models|--tools|-t|\
      --exclude-tools|-xt|--thinking|--export|--extension|-e|--skill|\
      --prompt-template|--theme|--use-theme)
        if (( i < $#args )); then
          i=$(( i + 1 ))
        fi
        if [[ $arg == --export ]] && (( i < $#args )); then
          next=${args[i+1]}
          if [[ $next != -* && $next != @* ]]; then
            i=$(( i + 1 ))
          fi
        fi
        ;;
      --mode|--tui-mode)
        next=${args[i+1]-}
        if (( i < $#args )) && [[ $next != -* ]]; then
          i=$(( i + 1 ))
        fi
        ;;
      --list-models)
        next=${args[i+1]-}
        if (( i < $#args )) && [[ $next != -* && $next != @* ]]; then
          i=$(( i + 1 ))
        fi
        ;;
      --print|-p)
        if (( i < $#args )); then
          next=${args[i+1]}
          if [[ $next == @* || $next != -* || $next == ---* ]]; then
            print -u2 -- 'pi: positional arguments are disabled; pass options or a pi subcommand'
            return 2
          fi
        fi
        ;;
      --no-tools|-nt|--no-builtin-tools|-nbt)
        add_nbt=0 ;;
      --continue|-c|--resume|-r|--no-session|--no-extensions|-ne|\
      --no-mcp|--no-skills|-ns|--no-prompt-templates|-np|--no-themes|\
      --no-context-files|-nc|--verbose|--approve|-a|--no-approve|-na|\
      --offline|--help|-h|--version|-v)
        ;;
      --*)
        if [[ $arg != *=* ]] && (( i < $#args )); then
          next=${args[i+1]}
          if [[ $next != -* && $next != @* ]]; then
            i=$(( i + 1 ))
          fi
        fi
        ;;
      -* )
        ;;
      *)
        print -u2 -- 'pi: positional arguments are disabled; pass options or a pi subcommand'
        return 2 ;;
    esac
    i=$(( i + 1 ))
  done

  if (( add_nbt )); then
    command pi -nbt "$@"
  else
    command pi "$@"
  fi
}
di() { for arg in $@; do nix profile add nixpkgs#$arg; done }
ds() { unbuffer nix-search -d "$@" | less }
mt() { mkdir -p "$(dirname "$1")" && touch "$1" && xdg-open "$1"}
mdcd() {
  if [ $#@ -gt 1 ]; then
    mkdir -p $@
  else
    mkdir -p $@ && cd $_
  fi
}
mkv_subs_set_default() { # set eng subs
  if [[ -z "$*" || -d "$*" ]]; then
    find "$@" -maxdepth 1 -name '*.mkv' -type f | while read -r file; do
      echo "$file"
      mkv_subs_set_default_file "$file"
    done
  else
    mkv_subs_set_default_file "$@"
  fi
}
mkv_subs_set_default_file() {
  sub_count=0
  eng_sub_count=
  while read -r line; do
    if [[ $line =~ 'Track type: subtitles' ]]; then
      ((sub_count += 1))
    elif [[ $line =~ 'Language: eng' ]]; then
      eng_sub_count=$sub_count
    fi
  done < <(mkvinfo "$@")
  echo ${eng_sub_count:=$sub_count}
  mkvpropedit "$@" --edit track:s --set flag-default=0 >/dev/null 2>&1
  mkvpropedit "$@" --edit track:s"$eng_sub_count" --set flag-default=1
}
media_probe() { # Samsung Smart TV does not support some audio codecs
  for i in "$@"; do
    echo "--> $i"
    ffprobe 2>&1 "$i" | grep -P '^ *Stream #'
  done
}
timestampify() { while read line; do echo "$(date +%T): $line"; done }

# eval "$(fzf --zsh)" # for <C-r> history search
