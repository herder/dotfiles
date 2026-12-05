for p in /opt/homebrew/opt/gnu-tar /usr/local/opt/gnu-tar; do
  [[ -d $p/libexec/gnubin ]] || continue
  PATH="$p/libexec/gnubin:$PATH"
  MANPATH="$p/libexec/gnuman:$MANPATH"
done
