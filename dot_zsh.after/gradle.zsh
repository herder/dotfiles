# Run the project's gradlew from anywhere below it, else gradle.
gradle() {
  local dir=$PWD
  while [[ $dir != / ]]; do
    [[ -x $dir/gradlew ]] && { $dir/gradlew "$@"; return; }
    dir=${dir:h}
  done
  command gradle "$@"
}
