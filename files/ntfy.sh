#!/bin/sh
# ntfy.sh - publish a message to an ntfy topic (OpenWrt/ash)
#
# Configuration: /etc/ntfy.conf in curl -K format (mode 600).
# Default server: https://ntfy.sh
#
# Usage:
#   ntfy.sh [options] [message ...]
#   printf '%s' "msg" | ntfy.sh [options]
#
# Options:
#   -t, --topic TOPIC       override topic (overrides url in config)
#   -s, --server URL        override server base URL
#   -p, --priority LEVEL    min|low|default|high|urgent (or 1-5)
#   -T, --tags TAGS         comma-separated tags/emojis
#   -H, --title TITLE       message title
#   -c, --click URL         click URL
#   -a, --actions SPEC      ntfy actions header
#   -e, --email ADDR        email header
#   -f, --facility NAME     append "-NAME" to the topic
#   -w, --timeout SEC       network timeout (default: 10)
#   -h, --help              show this help

set -u

CONFIG_FILE="${NTFY_CONFIG:-/etc/ntfy.conf}"

topic=""
server=""
priority=""
tags=""
title=""
click=""
actions=""
email=""
facility=""
timeout=""
message=""

while [ $# -gt 0 ]; do
    case "$1" in
        -t|--topic)     topic="$2"; shift 2 ;;
        -s|--server)    server="$2"; shift 2 ;;
        -p|--priority)  priority="$2"; shift 2 ;;
        -T|--tags)      tags="$2"; shift 2 ;;
        -H|--title)     title="$2"; shift 2 ;;
        -c|--click)     click="$2"; shift 2 ;;
        -a|--actions)   actions="$2"; shift 2 ;;
        -e|--email)     email="$2"; shift 2 ;;
        -f|--facility)  facility="$2"; shift 2 ;;
        -w|--timeout)   timeout="$2"; shift 2 ;;
        -h|--help)
            sed -n '2,22s/^# //p' "$0"
            exit 0
            ;;
        --)
            shift
            if [ -z "$message" ]; then
                message="$*"
            else
                message="$message $*"
            fi
            break
            ;;
        *)
            if [ -z "$message" ]; then
                message="$1"
            else
                message="$message $1"
            fi
            shift
            ;;
    esac
done

if [ -z "$message" ]; then
    message="$(cat)"
fi

timeout="${timeout:-10}"

# Extract the URL from the config file (if any).
config_url=""
if [ -r "$CONFIG_FILE" ]; then
    config_url=$(sed -n 's/^[[:space:]]*url[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$CONFIG_FILE" | head -n 1)
fi

# Derive defaults from the config URL when the caller did not override them.
if [ -z "$server" ]; then
    if [ -n "$config_url" ]; then
        server="${config_url%/*}"
    else
        server="https://ntfy.sh"
    fi
fi
if [ -z "$topic" ]; then
    if [ -n "$config_url" ]; then
        topic="${config_url##*/}"
    else
        topic="$(hostname 2>/dev/null || uname -n)"
    fi
fi

if [ -n "$facility" ]; then
    topic="${topic}-${facility}"
fi

if [ -z "$topic" ]; then
    echo "ntfy.sh: topic is required (use -t or configure url in $CONFIG_FILE)" >&2
    exit 2
fi
if [ -z "$message" ]; then
    echo "ntfy.sh: message is required" >&2
    exit 2
fi

server="${server%/}"
url="${server}/${topic}"

# Optional token from environment (in addition to any token in the config).
env_auth=""
if [ -n "${NTFY_TOKEN:-}" ]; then
    env_auth="Authorization: Bearer ${NTFY_TOKEN}"
fi

# Decide whether we can use the original config unchanged.
override=0
# We cannot easily detect -s/-t/-f after the fact, so track via variables:
# If the computed URL differs from the config URL, we need a temporary config.
if [ -n "$config_url" ] && [ "$url" != "$config_url" ]; then
    override=1
fi
if [ -z "$config_url" ]; then
    # No config URL: build a minimal temporary config.
    override=1
fi

tmpconf=""
cleanup() {
    [ -n "$tmpconf" ] && rm -f "$tmpconf"
}
trap cleanup EXIT INT TERM

if [ "$override" -eq 1 ]; then
    tmpconf=$(mktemp 2>/dev/null || printf '/tmp/ntfy.%s' "$$")
    # Copy everything from the original config except the url line.
    if [ -r "$CONFIG_FILE" ]; then
        grep -v '^[[:space:]]*url[[:space:]]*=' "$CONFIG_FILE" > "$tmpconf" 2>/dev/null || true
    else
        : > "$tmpconf"
    fi
    printf 'url = "%s"\n' "$url" >> "$tmpconf"
    conf_to_use="$tmpconf"
else
    conf_to_use="$CONFIG_FILE"
fi

# Build curl argv.
set -- -fsS --max-time "$timeout" -K "$conf_to_use"
[ -n "$priority" ] && set -- "$@" -H "Priority: $priority"
[ -n "$tags" ]     && set -- "$@" -H "Tags: $tags"
[ -n "$title" ]    && set -- "$@" -H "Title: $title"
[ -n "$click" ]    && set -- "$@" -H "Click: $click"
[ -n "$actions" ]  && set -- "$@" -H "Actions: $actions"
[ -n "$email" ]    && set -- "$@" -H "Email: $email"
[ -n "$env_auth" ] && set -- "$@" -H "$env_auth"
set -- "$@" -d "$message"

curl "$@"
