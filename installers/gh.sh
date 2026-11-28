#!/usr/bin/env bash
set -euo pipefail
installer_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$installer_dir/../lib/ubuntu.sh"
require_ubuntu

apt_refresh
apt_install ca-certificates curl
temp_dir=$(mktemp -d)
trap 'rm -rf -- "$temp_dir"' EXIT
download -o "$temp_dir/gh.gpg" https://cli.github.com/packages/githubcli-archive-keyring.gpg
"${root[@]}" install -D -m 0644 "$temp_dir/gh.gpg" /etc/apt/keyrings/githubcli.gpg
printf 'deb [arch=%s signed-by=/etc/apt/keyrings/githubcli.gpg] https://cli.github.com/packages stable main\n' "$(dpkg --print-architecture)" |
    "${root[@]}" tee /etc/apt/sources.list.d/github-cli.list >/dev/null
apt_refresh
apt_install gh
gh --version
