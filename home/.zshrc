if [[ -e ${PROFILE_TRANSIENT:="~/.profile_transient"} ]]; then
  . "$PROFILE_TRANSIENT";
fi

function set_terminal_title() {
  echo -en "\e]2;$(sed s@^$HOME@~@ <<<$PWD)" # Q: it had \a at the end on stackoverflow. Is it needed?
}
autoload -U add-zsh-hook && add-zsh-hook precmd set_terminal_title

# OPTIONS
setopt NOHISTEXPAND AUTOCD NO_HUP GLOB_DOTS
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY

. ~/.config/zsh/keymaps
. ~/.config/zsh/expand-dots
. ~/.config/zsh/aliases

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

gdnp() { git --no-pager diff --color=always "$@" | delta --paging=never }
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
dict() {command dict "$@" 2>&1 | less -R;}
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
