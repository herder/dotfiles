# Sources a command's shell-init output from a cache instead of spawning it on every startup.
# Regenerates when the binary changes; a mise shim resolves to mise itself, so also watch the
# tool's mise install dir, which changes on every upgrade.
# Usage: cached_eval <mise tool name> <command...>
cached_eval() {
  local tool=$1; shift
  (( $+commands[$1] )) || return 0
  local cache=$ZSH_CACHE_DIR/eval/${tool}_${1:t}.zsh
  local bin=${commands[$1]:A} installs=${MISE_DATA_DIR:-$HOME/.local/share/mise}/installs/$tool
  if [[ ! -s $cache || $bin -nt $cache || ( -d $installs && $installs -nt $cache ) ]]; then
    mkdir -p ${cache:h}
    if ! "$@" >| $cache; then
      rm -f $cache
      print -u2 "cached_eval: '$*' failed"
      return 1
    fi
  fi
  source $cache
}
