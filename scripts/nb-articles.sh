#!/usr/bin/env bash
set -euo pipefail

# --- Path detection ---
_find_cache_db() {
    local candidates=(
        "${NEWSBOAT_CACHE_FILE:-}"
        "${XDG_DATA_HOME:-$HOME/.local/share}/newsboat/cache.db"
        "$HOME/.newsboat/cache.db"
    )
    for f in "${candidates[@]}"; do
        [[ -n "$f" && -f "$f" ]] && echo "$f" && return
    done
    echo "Error: cache.db not found. Run newsboat at least once to create it." >&2
    exit 1
}

_find_lock_file() {
    local cache_dir
    cache_dir="$(dirname "$CACHE_DB")"
    # Newsboat lock file is typically cache.db.lock or in the same dir
    local candidates=(
        "${cache_dir}/cache.db.lock"
        "/tmp/newsboat.lock"
        "${cache_dir}/.lock"
    )
    for f in "${candidates[@]}"; do
        [[ -f "$f" ]] && echo "$f" && return
    done
    echo ""
}

_check_lock() {
    local lock
    lock="$(_find_lock_file)"
    if [[ -n "$lock" ]]; then
        echo "Error: Newsboat appears to be running (lock file: $lock)." >&2
        echo "Close newsboat before modifying the cache." >&2
        exit 1
    fi
}

_open_url() {
    local url="$1"
    if [[ "$(uname -s)" == "Darwin" ]]; then
        open "$url"
    else
        xdg-open "$url" 2>/dev/null || echo "$url"
    fi
}

CACHE_DB="$(_find_cache_db)"

usage() {
    cat <<'EOF'
Usage: nb-articles.sh <command> [args...]

Commands:
  unread                      List unread articles
  unread-count                Count unread articles
  recent [N]                  Show N most recent articles (default 20)
  search <term>               Search article titles and content
  list-feed <name_or_url>     List articles from a specific feed
  mark-read <url_or_guid>     Mark article read
  mark-all-read               Mark all articles read
  mark-feed-read <feed_url>   Mark all articles in a feed read
  stats                       Per-feed article counts (total, unread)
  open <url>                  Open article URL in browser
EOF
    exit 1
}

# --- Commands ---
cmd_unread() {
    sqlite3 -separator '	' "$CACHE_DB" "
        SELECT
            datetime(i.pubDate, 'unixepoch', 'localtime') AS date,
            COALESCE(f.title, f.rssurl) AS feed,
            i.title,
            i.url
        FROM rss_item i
        LEFT JOIN rss_feed f ON i.feedurl = f.rssurl
        WHERE i.unread = 1 AND i.deleted = 0
        ORDER BY i.pubDate DESC;
    "
}

cmd_unread_count() {
    newsboat -x print-unread
}

cmd_recent() {
    local n="${1:-20}"
    sqlite3 -separator '	' "$CACHE_DB" "
        SELECT
            datetime(i.pubDate, 'unixepoch', 'localtime') AS date,
            COALESCE(f.title, f.rssurl) AS feed,
            i.title,
            CASE WHEN i.unread = 1 THEN '*' ELSE '' END AS new,
            i.url
        FROM rss_item i
        LEFT JOIN rss_feed f ON i.feedurl = f.rssurl
        WHERE i.deleted = 0
        ORDER BY i.pubDate DESC
        LIMIT $n;
    "
}

cmd_search() {
    local term="$1"
    sqlite3 -separator '	' "$CACHE_DB" "
        SELECT
            datetime(i.pubDate, 'unixepoch', 'localtime') AS date,
            COALESCE(f.title, f.rssurl) AS feed,
            i.title,
            i.url
        FROM rss_item i
        LEFT JOIN rss_feed f ON i.feedurl = f.rssurl
        WHERE (i.title LIKE '%${term}%' OR i.content LIKE '%${term}%')
            AND i.deleted = 0
        ORDER BY i.pubDate DESC;
    "
}

cmd_list_feed() {
    local query="$1"
    sqlite3 -separator '	' "$CACHE_DB" "
        SELECT
            datetime(i.pubDate, 'unixepoch', 'localtime') AS date,
            i.title,
            CASE WHEN i.unread = 1 THEN '*' ELSE '' END AS new,
            i.url
        FROM rss_item i
        LEFT JOIN rss_feed f ON i.feedurl = f.rssurl
        WHERE (f.title LIKE '%${query}%' OR f.rssurl LIKE '%${query}%')
            AND i.deleted = 0
        ORDER BY i.pubDate DESC;
    "
}

cmd_mark_read() {
    _check_lock
    local identifier="$1"
    local affected
    affected=$(sqlite3 "$CACHE_DB" "
        UPDATE rss_item SET unread = 0
        WHERE (url = '${identifier}' OR guid = '${identifier}')
            AND unread = 1;
        SELECT changes();
    ")
    echo "Marked $affected article(s) as read."
}

cmd_mark_all_read() {
    _check_lock
    local affected
    affected=$(sqlite3 "$CACHE_DB" "
        UPDATE rss_item SET unread = 0 WHERE unread = 1;
        SELECT changes();
    ")
    echo "Marked $affected article(s) as read."
}

cmd_mark_feed_read() {
    _check_lock
    local query="$1"
    local affected
    affected=$(sqlite3 "$CACHE_DB" "
        UPDATE rss_item SET unread = 0
        WHERE feedurl IN (
            SELECT rssurl FROM rss_feed
            WHERE title LIKE '%${query}%' OR rssurl LIKE '%${query}%'
        ) AND unread = 1;
        SELECT changes();
    ")
    echo "Marked $affected article(s) as read."
}

cmd_stats() {
    sqlite3 -separator '	' "$CACHE_DB" "
        SELECT
            COALESCE(f.title, f.rssurl) AS feed,
            COUNT(*) AS total,
            SUM(CASE WHEN i.unread = 1 THEN 1 ELSE 0 END) AS unread
        FROM rss_item i
        LEFT JOIN rss_feed f ON i.feedurl = f.rssurl
        WHERE i.deleted = 0
        GROUP BY f.rssurl
        ORDER BY unread DESC, total DESC;
    "
}

cmd_open() {
    local url="$1"
    _open_url "$url"
    echo "Opened: $url"
}

# --- Dispatch ---
[[ $# -lt 1 ]] && usage

case "$1" in
    unread)          cmd_unread ;;
    unread-count)    cmd_unread_count ;;
    recent)          cmd_recent "${2:-20}" ;;
    search)          [[ $# -lt 2 ]] && { echo "Usage: nb-articles.sh search <term>" >&2; exit 1; }; cmd_search "$2" ;;
    list-feed)       [[ $# -lt 2 ]] && { echo "Usage: nb-articles.sh list-feed <name_or_url>" >&2; exit 1; }; cmd_list_feed "$2" ;;
    mark-read)       [[ $# -lt 2 ]] && { echo "Usage: nb-articles.sh mark-read <url_or_guid>" >&2; exit 1; }; cmd_mark_read "$2" ;;
    mark-all-read)   cmd_mark_all_read ;;
    mark-feed-read)  [[ $# -lt 2 ]] && { echo "Usage: nb-articles.sh mark-feed-read <feed_url>" >&2; exit 1; }; cmd_mark_feed_read "$2" ;;
    stats)           cmd_stats ;;
    open)            [[ $# -lt 2 ]] && { echo "Usage: nb-articles.sh open <url>" >&2; exit 1; }; cmd_open "$2" ;;
    *)               usage ;;
esac
