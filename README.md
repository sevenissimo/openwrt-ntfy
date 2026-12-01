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

## Example: WAN up notification

A minimal hotplug script that notifies when the uplink comes up is provided in
`examples/hotplug.d/iface/99-ntfy-wan`.

Install it on the router:

```sh
mkdir -p /etc/hotplug.d/iface
cp examples/hotplug.d/iface/99-ntfy-wan /etc/hotplug.d/iface/99-ntfy-wan
chmod +x /etc/hotplug.d/iface/99-ntfy-wan
```

It triggers on `ifup` of the uplink interface (detected via
`/lib/functions/network.sh` instead of being hardcoded to `wan`), waits for
real internet reachability (ping to 1.1.1.1), and **notifies on every ifup by
default**. Set `NTFY_NOTIFY_ONCE=1` to notify only the first time per boot
(lockfile in `/tmp`, cleared on reboot) -- kept as an example of that pattern.

The wait + notification run in the background, because hotplug handlers are
killed if they block for too long.

If you use the `pingcheck` package, a simpler variant is available in
`examples/pingcheck/online.d/99-ntfy-wan`: pingcheck only invokes it once
connectivity is confirmed, so no interface detection or ping wait is needed.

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
