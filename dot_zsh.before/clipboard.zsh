# clipcopy [file] / clippaste, as oh-my-zsh's lib/clipboard.zsh named them; zvm.zsh uses them.
if [[ $OSTYPE == darwin* ]]; then
  clipcopy() { pbcopy < "${1:-/dev/stdin}"; }
  clippaste() { pbpaste; }
elif [[ -n $WAYLAND_DISPLAY ]]; then
  clipcopy() { wl-copy < "${1:-/dev/stdin}"; }
  clippaste() { wl-paste --no-newline; }
else
  clipcopy() { xclip -selection clipboard -in < "${1:-/dev/stdin}"; }
  clippaste() { xclip -selection clipboard -out; }
fi
