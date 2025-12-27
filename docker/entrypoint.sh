#!/bin/bash
set -e

test -n "$DEBUG" && { printenv; echo "$@"; }

# Pre-startup script hook
if [ -f /prestartup.sh ]; then
    chmod +x /prestartup.sh
    . /prestartup.sh
fi

echo "Available commands:"
which gcc g++ i686-w64-mingw32-gcc x86_64-w64-mingw32-gcc upx make wine go 2>/dev/null | sort -u

# Test MinGW + Wine pipeline (safe, ignores failure if no GUI)
#printf '#include <stdio.h>\nint main(){printf("Hello!");return 0;}\n' > /sources/hello.c
#x86_64-w64-mingw32-gcc /sources/hello.c -o /builds/hello.exe || true
#wine /builds/hello.exe >/dev/null 2>&1 || true
#rm -f /sources/hello.c /builds/hello.exe || true

#######################################
# IF ALREADY NON-ROOT → DO NOT USE GOSU
#######################################
if [ "$(id -u)" != "0" ]; then
    # User chosen with -u, we respect it
    if [ -f /startup.sh ]; then
        chmod +x /startup.sh
        exec /startup.sh "$@"
    fi

    # If no arguments → interactive shell
    if [ $# -eq 0 ]; then exec /bin/bash; fi

    # One argument → shell command
    if [ $# -eq 1 ]; then exec /bin/bash -c "$@"; fi

    # Multiple args → run directly
    exec "$@"
fi

#######################################
# ROOT BEHAVIOR — USE GOSU TO SWITCH USER
#######################################
# Default user name
USER_NAME=${USER_NAME:-user}

# If user exists, switch. If not — run as root.
if id "$USER_NAME" >/dev/null 2>&1; then
    if [ -f /startup.sh ]; then
        chmod +x /startup.sh
        exec gosu "$USER_NAME" /startup.sh "$@"
    fi

    if [ $# -eq 0 ]; then exec gosu "$USER_NAME" /bin/bash; fi
    if [ $# -eq 1 ]; then exec gosu "$USER_NAME" /bin/bash -c "$@"; fi

    exec gosu "$USER_NAME" "$@"
else
    echo "[WARN] User '$USER_NAME' does not exist, running as root."
    if [ -f /startup.sh ]; then
        chmod +x /startup.sh
        exec /startup.sh "$@"
    fi

    if [ $# -eq 0 ]; then exec /bin/bash; fi
    if [ $# -eq 1 ]; then exec /bin/bash -c "$@"; fi

    exec "$@"
fi
