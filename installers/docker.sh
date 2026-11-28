#!/usr/bin/env bash
set -euo pipefail
installer_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$installer_dir/../lib/ubuntu.sh"
require_ubuntu

if docker info >/dev/null 2>&1 && docker compose version; then
    exit 0
fi
if command -v docker >/dev/null; then
    if "${root[@]}" docker info >/dev/null 2>&1 && "${root[@]}" docker compose version; then
        exit 0
    fi
    if [[ -f /etc/apt/sources.list.d/setup-docker.list ]] && installed docker-ce && [[ -d /run/systemd/system ]]; then
        "${root[@]}" systemctl enable --now docker
        "${root[@]}" docker info >/dev/null
        "${root[@]}" docker compose version
        exit 0
    fi
    die 'An existing Docker installation needs attention. Start its daemon or enable its WSL integration, then retry.'
fi
apt_refresh
apt_install ca-certificates curl
temp_dir=$(mktemp -d)
trap 'rm -rf -- "$temp_dir"' EXIT
download -o "$temp_dir/docker.asc" https://download.docker.com/linux/ubuntu/gpg
"${root[@]}" install -D -m 0644 "$temp_dir/docker.asc" /etc/apt/keyrings/docker.asc
printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu %s stable\n' \
    "$(dpkg --print-architecture)" "${UBUNTU_CODENAME:-$VERSION_CODENAME}" |
    "${root[@]}" tee /etc/apt/sources.list.d/setup-docker.list >/dev/null
apt_refresh
apt_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
if [[ -d /run/systemd/system ]]; then
    "${root[@]}" systemctl enable --now docker
fi
docker compose version
"${root[@]}" docker info >/dev/null || die 'Docker packages are installed. Start the Docker daemon before using them.'
