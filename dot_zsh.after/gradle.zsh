# Run the project's gradlew from anywhere below it, else gradle. Only a gradlew you own:
# the walk up can reach shared dirs such as /tmp.
gradle() {
  local dir=$PWD
  while [[ $dir != / ]]; do
    [[ -x $dir/gradlew && -O $dir/gradlew ]] && { $dir/gradlew "$@"; return; }
    dir=${dir:h}
  done
  command gradle "$@"
}
