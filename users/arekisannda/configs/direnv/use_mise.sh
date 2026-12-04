use_mise() {
  watch_file mise.toml mise.local.toml .mise.toml .tool-versions
  direnv_load mise exec -- direnv dump
}
