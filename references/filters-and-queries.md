# Newsboat Filter Expressions & Query Feeds

## Filter Expression Syntax

Filters are used in query feeds, `define-filter`, `ignore-article`, `highlight-article`, and `highlight-feed`.

### Article Attributes

| Attribute | Type | Description |
|-----------|------|-------------|
| `title` | string | Article title |
| `link` | string | Article URL |
| `author` | string | Article author |
| `content` | string | Article body (HTML stripped) |
| `date` | date | Publication date |
| `guid` | string | Unique article identifier |
| `unread` | string | `"yes"` or `"no"` |
| `enclosure_url` | string | Podcast/media attachment URL |
| `enclosure_type` | string | MIME type of enclosure |
| `flags` | string | User-assigned flags |
| `age` | integer | Age in days |

### Feed Attributes

| Attribute | Type | Description |
|-----------|------|-------------|
| `feedtitle` | string | Feed title |
| `feedlink` | string | Feed URL |
| `rssurl` | string | RSS feed URL |
| `feedindex` | integer | Feed position in list |
| `tags` | string | Space-separated tag list |
| `firsttag` | string | First tag |
| `description` | string | Feed description |
| `unread_count` | integer | Unread article count |
| `total_count` | integer | Total article count |
| `articlecount` | integer | Article count |
| `unreadarticlecount` | integer | Unread article count |
| `latest_article` | date | Most recent article |
| `oldest_article` | date | Oldest article |

### Operators

| Operator | Works with | Description |
|----------|-----------|-------------|
| `==` or `=` | string, int | Equals |
| `!=` | string, int | Not equals |
| `=~` | string | Regex match (POSIX extended, case-insensitive) |
| `!~` | string | Regex non-match |
| `<` | int, date | Less than |
| `>` | int, date | Greater than |
| `<=` | int, date | Less or equal |
| `>=` | int, date | Greater or equal |
| `#` | string | Contains word (space-delimited list) |
| `!#` | string | Does not contain word |
| `between X:Y` | int | Range test (inclusive) |

### Logical Operators

- `and` — both must match
- `or` — either must match
- `not` — negate
- `( )` — grouping

### Examples

```
# Simple matches
title =~ "Linux"
author =~ "(John|Mary)"
age between 0:7
unread == "yes"

# Tag matching
tags # "tech"
tags # "news" and unread == "yes"

# Complex
( title =~ "Python" or title =~ "Rust" ) and age < 30
not ( tags # "noise" )
unread_count > 0 and total_count < 100
```

## Query Feeds

Virtual feeds defined in the urls file using filter expressions. They aggregate articles from other feeds.

### Syntax

```
"query:Feed Title:filter-expression"
```

### Examples

```
# All unread tech articles
"query:Unread Tech:tags # \"tech\" and unread = \"yes\""

# Recent news
"query:Fresh News:tags # \"news\" and age < 3"

# YouTube only
"query:YouTube:rssurl =~ \"youtube.com\""

# Programming content (multiple tags)
"query:Programming:tags # \"programming\" or tags # \"tech\""

# High-volume feeds (to review separately)
"query:High Volume:unread_count > 50"

# Articles mentioning specific topics
"query:AI Articles:title =~ \"(AI|LLM|GPT|Claude)\" or content =~ \"artificial intelligence\""
```

### Tips
- Escape inner quotes with `\"` since the whole line is quoted
- Query feeds can reference feeds hidden with the `!` tag
- Query feeds appear as regular feeds in the feed list
- They don't duplicate articles — they're just filtered views

## define-filter

Predefined filters selectable with `F` key in TUI. Goes in config file.

```
define-filter "Unread only" "unread = \"yes\""
define-filter "Last 7 days" "age between 0:7"
define-filter "Tech feeds" "tags # \"tech\""
define-filter "Long reads" "content =~ \".{5000,}\""
```

## ignore-article (Killfile)

Automatically hide or discard articles matching a filter. Goes in config file.

### Syntax

```
ignore-article <feed_url_or_*> "filter-expression"
```

### Modes

```
ignore-mode "download"   # (default) discard before caching — saves space
ignore-mode "display"    # cache but hide — can still find via sqlite
```

### Examples

```
# Hide all retweets from nitter feeds
ignore-article "regex:https?://nitter.*" "title =~ \"^RT by\""

# Hide clickbait from all feeds
ignore-article "*" "title =~ \"(You Won't Believe|SHOCKING|😱)\""

# Hide short articles from a specific feed
ignore-article "https://example.com/feed" "content !~ \".{500,}\""

# Hide old articles
ignore-article "*" "age > 90"
```

## highlight-article / highlight-feed

Visual highlighting based on filter expressions. Goes in config file.

```
# Highlight articles by specific author
highlight-article "author =~ \"Simon Willison\"" green default bold

# Highlight feeds with many unread
highlight-feed "unread_count > 20" yellow default bold

# Highlight unread articles
highlight-article "unread = \"yes\"" cyan default

# Highlight articles with enclosures (podcasts)
highlight-article "enclosure_url != \"\"" magenta default
```
