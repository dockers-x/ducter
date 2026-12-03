#!/bin/sh
set -eu

if [ "$#" -gt 0 ]; then
    exec /usr/local/bin/ducter "$@"
fi

umask 077
mkdir -p "${DUCTER_DATA_DIR:-$HOME/.ducter}"
exec /usr/local/bin/ducter up --headless
