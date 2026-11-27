# openwrt-ntfy

Lightweight helper to send push notifications from OpenWrt to an [ntfy](https://ntfy.sh) server.

- Script: `ntfy.sh` (ash, uses `curl`)
- Config: `/etc/ntfy.conf` (curl `-K` format, mode `0600`)
- Default server: `https://ntfy.sh`

## Files

| Source | Destination |
|--------|-------------|
| `files/ntfy.sh` | `/usr/bin/ntfy` |
| `files/ntfy.conf` | `/etc/ntfy.conf` (mode `0600`) |

## Dependencies

- `curl` (add to your image or install via opkg)

## Manual install

```sh
sh install.sh
# then review/edit the topic:
vi /etc/ntfy.conf
```

## Usage

```sh
ntfy.sh "hello from openwrt"
ntfy.sh -t alerts -p high "something happened"
echo "message" | ntfy.sh -H "Title"
ntfy.sh -f syslog "log message"   # topic becomes <topic>-syslog
```

### Options

```
-t, --topic TOPIC       override topic
-s, --server URL        override server base URL
-p, --priority LEVEL    min|low|default|high|urgent (or 1-5)
-T, --tags TAGS         comma-separated tags/emojis
-H, --title TITLE       message title
-c, --click URL         click URL
-a, --actions SPEC      ntfy actions header
-e, --email ADDR        email header
-f, --facility NAME     append "-NAME" to the topic
-w, --timeout SEC       network timeout (default: 10)
```

Command-line options override values from `/etc/ntfy.conf`.

## Configuration

`/etc/ntfy.conf` uses curl `-K` syntax:

```conf
url = "https://ntfy.sh/replace-with-a-long-random-topic"

# Authentication (uncomment for protected topics/servers):
# header = "Authorization: Bearer REPLACE_WITH_TOKEN"
```

When using the public server, choose a long, random, unguessable topic name.
Treat the topic as a secret: anyone who knows it can read/publish messages.

Optional headers:

```conf
# header = "Priority: default"
# header = "Tags: openwrt"
# max-time = "10"
```

## Build as OpenWrt package

Place this directory in your feed or buildroot and build:

```sh
make package/ntfy.sh/compile V=s
```

## Security notes

- Keep `/etc/ntfy.conf` mode `0600` if it contains a bearer token.
- The script does not source the config file; it is parsed by `curl -K`.
- Avoid committing real tokens to git.
- On the public ntfy.sh service, use a high-entropy topic name.

## License

MIT
