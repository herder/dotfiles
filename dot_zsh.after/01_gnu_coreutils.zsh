# macOS: GNU coreutils and sed ahead of the BSD ones; ~/.local/bin assumes GNU flags.
for p in /opt/homebrew/opt/{coreutils,gnu-sed} /usr/local/opt/{coreutils,gnu-sed}; do
  [[ -d $p/libexec/gnubin ]] || continue
  PATH="$p/libexec/gnubin:$PATH"
  MANPATH="$p/libexec/gnuman:$MANPATH"
done
