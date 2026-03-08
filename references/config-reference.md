# Newsboat Config Reference

Config file location: `~/.config/newsboat/config` (or `~/.newsboat/config` legacy)

## Key Settings

| Setting | Default | Description |
|---------|---------|-------------|
| `auto-reload` | no | Automatically reload feeds at interval |
| `reload-time` | 60 | Auto-reload interval in minutes |
| `max-items` | 0 | Max articles per feed (0 = unlimited) |
| `browser` | `$BROWSER` or lynx | Command to open URLs (`%u` = URL placeholder) |
| `text-width` | 0 | Article text wrap width (0 = terminal width) |
| `show-read-feeds` | yes | Show feeds with no unread articles |
| `show-read-articles` | yes | Show read articles in article list |
| `delete-read-articles-on-quit` | no | Delete read articles when quitting |
| `keep-articles-days` | 0 | Auto-delete articles older than N days (0 = never) |
| `reload-threads` | 1 | Parallel feed reload threads |
| `download-retries` | 1 | Retry count for failed downloads |
| `download-timeout` | 30 | Download timeout in seconds |
| `prepopulate-query-feeds` | no | Populate query feeds on startup |
| `confirm-exit` | no | Ask before quitting |
| `cleanup-on-quit` | yes | Run cleanup when quitting |
| `suppress-first-reload` | no | Skip reload on first start |
| `cookie-cache` | "" | Path to cookie file for authenticated feeds |
| `user-agent` | "" | Custom User-Agent string |

## Sort Orders

| Setting | Options |
|---------|---------|
| `feed-sort-order` | `none`, `firsttag`, `title`, `articlecount`, `unreadarticlecount`, `lastupdated` (append `-asc`/`-desc`) |
| `article-sort-order` | `date`, `title`, `flags`, `author`, `link`, `guid` (append `-asc`/`-desc`) |

## Display Format Strings

| Setting | Format specifiers |
|---------|-------------------|
| `feedlist-format` | `%i` index, `%n` unread, `%u` unread count, `%t` title, `%T` tag, `%l` link, `%d` description, `%S` status |
| `articlelist-format` | `%i` index, `%f` flags, `%D` date, `%T` tag, `%t` title, `%a` author, `%L` link, `%F` feed title |
| `datetime-format` | Standard strftime format (`%Y-%m-%d`, `%b %d`, etc.) |

## Key Bindings

```
bind-key <key> <operation> [context]
unbind-key <key> [context]
```

Contexts: `feedlist`, `articlelist`, `article`, `tagselection`, `filterselection`, `urlview`, `podboat`, `dialogs`, `dirbrowser`, `filebrowser`, `help`, `searchresultslist`

Common operations: `quit`, `open`, `next`, `prev`, `next-unread`, `prev-unread`, `reload`, `reload-all`, `mark-all-feeds-read`, `mark-feed-read`, `toggle-article-read`, `toggle-show-read-feeds`, `open-in-browser`, `sort`, `rev-sort`, `search-next`, `pipe-to`, `save`, `help`

## Macros

```
macro <key> <operation1> ; <operation2> ; ...
```

Triggered by pressing macro-prefix (default `,`) then the key.

Example:
```
macro o open-in-browser ; toggle-article-read "open and mark read"
macro m set browser "mpv %u" ; open-in-browser ; set browser "open %u" -- "open in mpv"
```

## Colors

```
color <element> <fg> <bg> [attributes]
```

Elements: `listnormal`, `listfocus`, `listnormal_unread`, `listfocus_unread`, `info`, `article`, `end-of-text-marker`, `hint-key`, `hint-keys-delimiter`, `hint-separator`, `hint-description`, `title`

Colors: `default`, `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`, `color0`-`color255`

Attributes: `bold`, `underline`, `standout`, `dim`, `blink`, `protect`, `invis`, `italic`

## Highlights

```
highlight article "regex" fg bg [attributes]
highlight feedlist "regex" fg bg [attributes]
highlight-article "filter-expression" fg bg [attributes]
highlight-feed "filter-expression" fg bg [attributes]
```

## Notifications

| Setting | Description |
|---------|-------------|
| `notify-program` | Command called with notification message as `$1` |
| `notify-format` | Message format: `%d` new articles, `%n` unread, `%f` unread feeds |
| `notify-beep` | Terminal bell on new articles |
| `notify-screen` | GNU screen notification |
| `notify-xterm` | Set xterm title bar |
| `notify-always` | Notify even if no new articles |

## External Integration

| Setting | Description |
|---------|-------------|
| `bookmark-cmd` | Bookmark command (receives: URL, title, description, feed title) |
| `bookmark-autopilot` | Skip interactive bookmark prompt |
| `pager` | External pager for articles |
| `html-renderer` | HTML-to-text converter (default: internal) |
| `external-url-viewer` | Tool to handle extracted URLs |
| `proxy` | HTTP proxy `host:port` |
| `proxy-type` | `http`, `socks4`, `socks4a`, `socks5`, `socks5h` |

## URLs File Special Formats

```
# exec: — generate RSS from script output
exec:~/bin/fetch-hackernews.sh

# filter: — pipe feed through filter script
filter:~/bin/strip-ads.sh:https://example.com/feed

# query: — virtual feed from filter expression
"query:Unread Tech:tags # \"tech\" and unread = \"yes\""

# Hidden feed (! tag) — only visible via query feeds
https://example.com/feed.xml ! hidden

# Authenticated feed
https://user:pass@example.com/feed.xml
```

## Config File Features

```
# Include another config file
include "~/.config/newsboat/colors.conf"

# Shell evaluation in values
browser `echo $BROWSER`

# Line continuation
feedlist-format "%4i %n \
%11u %t"

# Run operations on startup
run-on-startup reload-all
```
