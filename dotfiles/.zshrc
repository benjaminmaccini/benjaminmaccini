# Begin General Config
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt APPEND_HISTORY

# Claude
export PATH="$HOME/.local/bin:$PATH"

# Run claude under srt. Settings are ~/.config/srt/default.json (installed by
# `make dotfiles`) + write access to the project + optional per-project extras in
# ~/.config/srt/<repo name>.json. Lists are combined; other values override.
# `command claude` skips the sandbox.
claude() {
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
  if [[ "$HOME/" == "${root%/}/"* ]]; then
    echo "claude: refusing to make $root writable in the sandbox; cd into a project" >&2
    return 1
  fi
  local conf=$HOME/.config/srt name=${root:t}
  local tmp=/tmp/claude/$name merged=$HOME/.cache/srt/$name.json
  local -a files=("$conf/default.json")
  [[ -e $conf/$name.json ]] && files+=("$conf/$name.json")
  mkdir -p "$tmp" "${merged:h}"
  jq -s --arg root "$root" '
    def merge($a; $b):
      if ($a|type) == "object" and ($b|type) == "object" then
        reduce ($b|keys_unsorted[]) as $k ($a;
          .[$k] = if has($k) then merge(.[$k]; $b[$k]) else $b[$k] end)
      elif ($a|type) == "array" and ($b|type) == "array" then $a + $b | unique
      else $b end;
    reduce .[] as $f ({}; merge(.; $f)) | .filesystem.allowWrite += [$root]
  ' "${files[@]}" > "$merged" || return 1
  echo "claude: sandboxed with srt ($root)" >&2
  # `--` stops srt from taking claude's own flags (-c, -d, -s)
  CLAUDE_CODE_TMPDIR=$tmp srt --settings "$merged" -- claude "$@"
}

# Homebrew
export PATH="/usr/local/sbin:$PATH"
export HOMEBREW_NO_AUTO_UPDATE=1

# Go CLI stuff
export PATH="/usr/local/opt/sqlite/bin:$PATH"

# Sensor watch
export PATH="/Applications/ARM/bin:$PATH"

# Podman host override (for supabase)
export DOCKER_HOST="unix://$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}')"
