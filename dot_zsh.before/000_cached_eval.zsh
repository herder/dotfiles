# Saves a command's output to a cache file, regenerating it when the binary changes; a mise
# shim resolves to mise itself, so also watch the tool's mise install dir, which changes on
# every upgrade.
# Usage: _cached_output <cache file> <mise tool name> <command...>
_cached_output() {
  local cache=$1 tool=$2; shift 2
  (( $+commands[$1] )) || return 1
  local bin=${commands[$1]:A} installs=${MISE_DATA_DIR:-$HOME/.local/share/mise}/installs/$tool
  [[ -s $cache && ! $bin -nt $cache && ! ( -d $installs && $installs -nt $cache ) ]] && return 0
  mkdir -p ${cache:h}
  "$@" >| $cache && return 0
  rm -f $cache
  print -u2 "_cached_output: '$*' failed"
  return 1
}

# Sources a command's shell-init output instead of spawning it on every startup.
# Usage: cached_eval <mise tool name> <command...>
cached_eval() {
  local cache=$ZSH_CACHE_DIR/eval/${1}_${2:t}.zsh
  _cached_output $cache "$@" && source $cache
}

# Installs a `#compdef` completion script on fpath, so compinit autoloads it on first Tab
# instead of every shell parsing it at startup.
# Usage: cached_completion <command name> <mise tool name> <command...>
cached_completion() {
  local name=$1; shift
  _cached_output $ZSH_CACHE_DIR/completions/_$name "$@"
}
