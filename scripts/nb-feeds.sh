#!/usr/bin/env bash
set -euo pipefail

# --- Path detection ---
_find_urls_file() {
    local candidates=(
        "${NEWSBOAT_URLS_FILE:-}"
        "${XDG_CONFIG_HOME:-$HOME/.config}/newsboat/urls"
        "$HOME/.newsboat/urls"
    )
    for f in "${candidates[@]}"; do
        [[ -n "$f" && -f "$f" ]] && echo "$f" && return
    done
    # Default to XDG path even if it doesn't exist yet
    echo "${XDG_CONFIG_HOME:-$HOME/.config}/newsboat/urls"
}

URLS_FILE="$(_find_urls_file)"

# --- Helpers ---
_ensure_urls_file() {
    if [[ ! -f "$URLS_FILE" ]]; then
        mkdir -p "$(dirname "$URLS_FILE")"
        touch "$URLS_FILE"
        echo "Created urls file: $URLS_FILE" >&2
    fi
}

usage() {
    cat <<'EOF'
Usage: nb-feeds.sh <command> [args...]

Commands:
  list                        List all feeds (URL, title, tags)
  list-tagged <tag>           List feeds with a specific tag
  tags                        List all unique tags
  add <url> [tag1 tag2 ...]   Add a feed with optional tags
  add-yt <channel_id> [tags]  Add YouTube channel RSS feed
  remove <url>                Remove a feed by URL
  rename <url> "~Title"       Set display title for a feed
  search <query>              Search feeds by URL or title
  count                       Count total feeds
  export-opml                 Export feeds as OPML 2.0
  import-opml <file>          Import feeds from OPML file
EOF
    exit 1
}

# --- Commands ---
cmd_list() {
    _ensure_urls_file
    while IFS= read -r line; do
        # Skip comments and blank lines
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        [[ -z "${line// }" ]] && continue
        echo "$line"
    done < "$URLS_FILE"
}

cmd_list_tagged() {
    local tag="$1"
    _ensure_urls_file
    while IFS= read -r line; do
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        [[ -z "${line// }" ]] && continue
        # Check if tag appears as a standalone word (not inside quotes)
        # Extract the non-URL part (everything after the first token, excluding quoted strings)
        local url
        url=$(echo "$line" | awk '{print $1}')
        local rest
        rest="${line#"$url"}"
        # Remove quoted strings (titles like "~Name") to get just tags
        local tags_only
        tags_only=$(echo "$rest" | sed 's/"[^"]*"//g')
        if echo "$tags_only" | grep -qw "$tag"; then
            echo "$line"
        fi
    done < "$URLS_FILE"
}

cmd_tags() {
    _ensure_urls_file
    while IFS= read -r line; do
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        [[ -z "${line// }" ]] && continue
        local url
        url=$(echo "$line" | awk '{print $1}')
        local rest
        rest="${line#"$url"}"
        # Remove quoted strings to get just tags
        local tags_only
        tags_only=$(echo "$rest" | sed 's/"[^"]*"//g')
        # Print each tag on its own line
        for word in $tags_only; do
            [[ -n "$word" ]] && echo "$word"
        done
    done < "$URLS_FILE" | sort -u
}

cmd_add() {
    local url="$1"; shift
    _ensure_urls_file

    # Check for duplicates
    if grep -q "^${url}[[:space:]]" "$URLS_FILE" 2>/dev/null || grep -q "^${url}$" "$URLS_FILE" 2>/dev/null; then
        echo "Feed already exists: $url" >&2
        return 1
    fi

    local entry="$url"
    if [[ $# -gt 0 ]]; then
        entry="$url $*"
    fi
    echo "$entry" >> "$URLS_FILE"
    echo "Added: $entry"
}

cmd_add_yt() {
    local channel_id="$1"; shift
    local yt_url="https://www.youtube.com/feeds/videos.xml?channel_id=${channel_id}"
    cmd_add "$yt_url" "$@"
}

cmd_remove() {
    local url="$1"
    _ensure_urls_file

    if ! grep -q "$url" "$URLS_FILE"; then
        echo "Feed not found: $url" >&2
        return 1
    fi

    # Create backup
    cp "$URLS_FILE" "${URLS_FILE}.bak"

    # Remove lines containing this URL
    grep -v "^${url}" "$URLS_FILE.bak" > "$URLS_FILE"
    echo "Removed feed: $url"
    echo "Backup saved: ${URLS_FILE}.bak"
}

cmd_rename() {
    local url="$1"
    local title="$2"
    _ensure_urls_file

    if ! grep -q "^${url}" "$URLS_FILE"; then
        echo "Feed not found: $url" >&2
        return 1
    fi

    cp "$URLS_FILE" "${URLS_FILE}.bak"

    # Read the existing line
    local old_line
    old_line=$(grep "^${url}" "$URLS_FILE")

    # Remove any existing title (quoted string starting with ~)
    local cleaned
    cleaned=$(echo "$old_line" | sed 's/"~[^"]*"//')
    # Re-add with new title right after URL
    local feed_url
    feed_url=$(echo "$cleaned" | awk '{print $1}')
    local rest
    rest=$(echo "$cleaned" | sed "s|^${feed_url}||" | sed 's/^[[:space:]]*//')

    local new_line="${feed_url} \"${title}\""
    [[ -n "$rest" ]] && new_line="${new_line} ${rest}"

    sed -i.tmp "s|^${url}.*|${new_line}|" "$URLS_FILE"
    rm -f "${URLS_FILE}.tmp"
    echo "Renamed: $new_line"
}

cmd_search() {
    local query="$1"
    _ensure_urls_file
    grep -i "$query" "$URLS_FILE" | grep -v "^[[:space:]]*#" || echo "No matches found."
}

cmd_count() {
    _ensure_urls_file
    local count=0
    while IFS= read -r line; do
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        [[ -z "${line// }" ]] && continue
        ((count++))
    done < "$URLS_FILE"
    echo "$count feeds"
}

cmd_export_opml() {
    newsboat --export-to-opml2
}

cmd_import_opml() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        echo "File not found: $file" >&2
        return 1
    fi
    newsboat -i "$file"
    echo "Imported feeds from: $file"
}

# --- Dispatch ---
[[ $# -lt 1 ]] && usage

case "$1" in
    list)         cmd_list ;;
    list-tagged)  [[ $# -lt 2 ]] && { echo "Usage: nb-feeds.sh list-tagged <tag>" >&2; exit 1; }; cmd_list_tagged "$2" ;;
    tags)         cmd_tags ;;
    add)          [[ $# -lt 2 ]] && { echo "Usage: nb-feeds.sh add <url> [tags...]" >&2; exit 1; }; shift; cmd_add "$@" ;;
    add-yt)       [[ $# -lt 2 ]] && { echo "Usage: nb-feeds.sh add-yt <channel_id> [tags...]" >&2; exit 1; }; shift; cmd_add_yt "$@" ;;
    remove)       [[ $# -lt 2 ]] && { echo "Usage: nb-feeds.sh remove <url>" >&2; exit 1; }; cmd_remove "$2" ;;
    rename)       [[ $# -lt 3 ]] && { echo "Usage: nb-feeds.sh rename <url> \"~Title\"" >&2; exit 1; }; cmd_rename "$2" "$3" ;;
    search)       [[ $# -lt 2 ]] && { echo "Usage: nb-feeds.sh search <query>" >&2; exit 1; }; cmd_search "$2" ;;
    count)        cmd_count ;;
    export-opml)  cmd_export_opml ;;
    import-opml)  [[ $# -lt 2 ]] && { echo "Usage: nb-feeds.sh import-opml <file>" >&2; exit 1; }; cmd_import_opml "$2" ;;
    *)            usage ;;
esac
