if type mvnd >/dev/null 2>&1; then
  alias mvn='mvnd'
  # The oh-my-zsh mvn plugin completes via old-style compctl, which compdef can't alias.
  (( $+functions[listMavenCompletions] )) && compctl -K listMavenCompletions mvnd
fi
