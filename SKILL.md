---
name: newsboat
description: Manage newsboat RSS feeds and articles from the CLI — add/remove/list/tag feeds, search/read/mark articles, reload, OPML import/export, and cache maintenance. Use when the user mentions RSS, newsboat, feeds, subscriptions to blogs or websites, or wants to manage their reading list.
---

# Newsboat RSS Management

All operations use shell scripts in `${CLAUDE_SKILL_DIR}/scripts/` that wrap newsboat CLI commands, urls file editing, and sqlite3 cache queries. No TUI needed.

## Paths

Scripts auto-detect paths via XDG env vars with fallbacks:
- **urls file**: `$XDG_CONFIG_HOME/newsboat/urls` or `~/.config/newsboat/urls` or `~/.newsboat/urls`
- **config**: `$XDG_CONFIG_HOME/newsboat/config` or `~/.config/newsboat/config` or `~/.newsboat/config`
- **cache.db**: `$XDG_DATA_HOME/newsboat/cache.db` or `~/.local/share/newsboat/cache.db` or `~/.newsboat/cache.db`

## Feed Management

```bash
# List all feeds
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh list

# List feeds with a specific tag
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh list-tagged tech

# List all tags
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh tags

# Add a feed (with optional tags)
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh add "https://example.com/feed.xml" blog tech

# Add a YouTube channel by channel ID
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh add-yt "UCxxxxxx" youtube tech

# Remove a feed
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh remove "https://example.com/feed.xml"

# Set/change display title
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh rename "https://example.com/feed.xml" "~My Title"

# Search feeds by URL or title
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh search "python"

# Count feeds
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh count

# Export all feeds as OPML 2.0
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh export-opml

# Import feeds from OPML file
bash ${CLAUDE_SKILL_DIR}/scripts/nb-feeds.sh import-opml ~/feeds.opml
```

## Articles

```bash
# List unread articles
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh unread

# Count unread articles
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh unread-count

# Show N most recent articles (default 20)
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh recent 30

# Search article titles and content
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh search "kubernetes"

# List articles from a specific feed (by URL substring or feed title)
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh list-feed "Anthropic"

# Mark a specific article read (by URL or GUID)
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh mark-read "https://example.com/post"

# Mark all articles read
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh mark-all-read

# Mark all articles in a feed read (by feed URL substring)
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh mark-feed-read "example.com"

# Per-feed article stats (total, unread)
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh stats

# Open article in browser
bash ${CLAUDE_SKILL_DIR}/scripts/nb-articles.sh open "https://example.com/post"
```

## Status & Maintenance

```bash
# Reload all feeds
bash ${CLAUDE_SKILL_DIR}/scripts/nb-status.sh reload

# Reload feeds and print unread count
bash ${CLAUDE_SKILL_DIR}/scripts/nb-status.sh reload-status

# Compact the cache database
bash ${CLAUDE_SKILL_DIR}/scripts/nb-status.sh vacuum

# Remove cache entries for feeds no longer in urls file
bash ${CLAUDE_SKILL_DIR}/scripts/nb-status.sh cleanup

# Print file paths
bash ${CLAUDE_SKILL_DIR}/scripts/nb-status.sh db-path
bash ${CLAUDE_SKILL_DIR}/scripts/nb-status.sh config-path
bash ${CLAUDE_SKILL_DIR}/scripts/nb-status.sh urls-path
```

## Gotchas

- Do not modify `cache.db` while newsboat TUI is running — scripts check for the lock file and abort if detected
- `newsboat -x reload` can be slow with many feeds (fetches all sequentially)
- YouTube RSS feeds only show the latest 15 videos per channel
- `exec:` feeds in the urls file run a script whose stdout is parsed as RSS — powerful for custom sources
- For filter expression syntax and query feeds, see [references/filters-and-queries.md](references/filters-and-queries.md)
- For config options, macros, and keybindings, see [references/config-reference.md](references/config-reference.md)
