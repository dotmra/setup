#!/usr/bin/env bash
set -euo pipefail

if (( $# == 0 )) || [[ $1 == --help ]]; then
    printf '%s\n' 'Usage: bash bootstrap.sh [git] [gh] [php | php:VERSION] [composer] [nvm] [node:VERSION] [docker] [bash]' 'php selects every version script in installers/php/.'
    exit 0
fi

for command in curl tar mktemp; do
    command -v "$command" >/dev/null || {
        printf 'setup: %s is required.\n' "$command" >&2
        exit 1
    }
done

setup_dir=$(mktemp -d)
trap 'rm -rf -- "$setup_dir"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

curl --fail --silent --show-error --location --retry 2 \
    https://github.com/dotmra/setup/archive/refs/heads/main.tar.gz \
    -o "$setup_dir/setup.tar.gz"
tar -xzf "$setup_dir/setup.tar.gz" --strip-components=1 -C "$setup_dir"

# Keep installer prompts connected to the terminal when Bash reads this script from a pipe.
if ( : </dev/tty ) 2>/dev/null; then
    bash "$setup_dir/install.sh" "$@" </dev/tty
else
    bash "$setup_dir/install.sh" "$@" </dev/null
fi
