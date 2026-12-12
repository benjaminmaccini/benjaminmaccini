# Begin General Config
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt APPEND_HISTORY

# Homebrew
export PATH="/usr/local/sbin:$PATH"
export HOMEBREW_NO_AUTO_UPDATE=1

# Go CLI stuff
export PATH="/usr/local/opt/sqlite/bin:$PATH"

# Sensor watch
export PATH="/Applications/ARM/bin:$PATH"

# Podman host override (for supabase)
export DOCKER_HOST="unix://$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}')"
