#!/usr/bin/env bash
set -euo pipefail

# --- Path detection ---
_find_path() {
    local type="$1"
    case "$type" in
        urls)
            local candidates=(
                "${NEWSBOAT_URLS_FILE:-}"
                "${XDG_CONFIG_HOME:-$HOME/.config}/newsboat/urls"
                "$HOME/.newsboat/urls"
            )
            ;;
        config)
            local candidates=(
                "${XDG_CONFIG_HOME:-$HOME/.config}/newsboat/config"
                "$HOME/.newsboat/config"
            )
            ;;
        cache)
            local candidates=(
                "${NEWSBOAT_CACHE_FILE:-}"
                "${XDG_DATA_HOME:-$HOME/.local/share}/newsboat/cache.db"
                "$HOME/.newsboat/cache.db"
            )
            ;;
    esac
    for f in "${candidates[@]}"; do
        [[ -n "$f" && -f "$f" ]] && echo "$f" && return
    done
    # Return default XDG path
    case "$type" in
        urls)   echo "${XDG_CONFIG_HOME:-$HOME/.config}/newsboat/urls" ;;
        config) echo "${XDG_CONFIG_HOME:-$HOME/.config}/newsboat/config" ;;
        cache)  echo "${XDG_DATA_HOME:-$HOME/.local/share}/newsboat/cache.db" ;;
    esac
}

usage() {
    cat <<'EOF'
Usage: nb-status.sh <command>

Commands:
  reload          Reload all feeds
  reload-status   Reload feeds and print unread count
  vacuum          Compact the cache database
  cleanup         Remove cache entries for feeds no longer in urls file
  db-path         Print cache.db path
  config-path     Print config file path
  urls-path       Print urls file path
EOF
    exit 1
}

# --- Commands ---
cmd_reload() {
    echo "Reloading all feeds..." >&2
    newsboat -x reload
    echo "Done."
}

cmd_reload_status() {
    echo "Reloading all feeds..." >&2
    newsboat -x reload print-unread
}

cmd_vacuum() {
    echo "Compacting cache database..." >&2
    newsboat -X
    echo "Done."
}

cmd_cleanup() {
    echo "Removing orphaned cache entries..." >&2
    newsboat --cleanup
    echo "Done."
}

cmd_db_path() {
    _find_path cache
}

cmd_config_path() {
    _find_path config
}

cmd_urls_path() {
    _find_path urls
}

# --- Dispatch ---
[[ $# -lt 1 ]] && usage

case "$1" in
    reload)        cmd_reload ;;
    reload-status) cmd_reload_status ;;
    vacuum)        cmd_vacuum ;;
    cleanup)       cmd_cleanup ;;
    db-path)       cmd_db_path ;;
    config-path)   cmd_config_path ;;
    urls-path)     cmd_urls_path ;;
    *)             usage ;;
esac
