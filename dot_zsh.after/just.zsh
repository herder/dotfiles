# `just --completions zsh` only wraps this, which would still spawn just per shell.
cached_eval just env JUST_COMPLETE=zsh just
