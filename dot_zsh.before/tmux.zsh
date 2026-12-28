if [[ ! -d ~/.tmux/plugins/tpm ]]; then
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

# kmscon's Backspace sends ^H; unless that's the erase char, tmux takes it for C-h (select-pane -L)
[[ $COLORTERM == kmscon && -z $TMUX ]] && stty erase '^H'

# A new terminal attaches to tmux (or starts it) and closes when tmux exits. Runs before the
# rest of the config: this outer shell only ever hosts the tmux client.
if [[ $ZSH_TMUX_AUTOSTART == true && -z $TMUX && -z $ZSH_TMUX_AUTOSTARTED$INSIDE_EMACS$VIM$INTELLIJ_ENVIRONMENT_READER$ZED_TERM ]] \
    && (( $+commands[tmux] )); then
  export ZSH_TMUX_AUTOSTARTED=true
  tmux attach 2>/dev/null || tmux new-session
  exit
fi
