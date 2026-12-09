if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)" # not cached: the hook output depends on the environment
  cached_eval mise mise completion zsh
fi
