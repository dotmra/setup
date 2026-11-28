#!/usr/bin/env bash
set -euo pipefail
installer_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$installer_dir/../lib/ubuntu.sh"
require_ubuntu

(( EUID != 0 )) || die 'Run the NVM installer as the user who will use Node.'
export NVM_DIR="${NVM_DIR:-${XDG_CONFIG_HOME:+$XDG_CONFIG_HOME/nvm}}"
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [[ ! -s $NVM_DIR/nvm.sh ]]; then
    apt_refresh
    apt_install ca-certificates curl
    temp_dir=$(mktemp -d)
    trap 'rm -rf -- "$temp_dir"' EXIT
    download -o "$temp_dir/nvm-install.sh" https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/install.sh
    mkdir -p "$NVM_DIR"
    PROFILE=/dev/null METHOD=script bash "$temp_dir/nvm-install.sh"
fi
# NVM accepts unset variables internally.
set +u
source "$NVM_DIR/nvm.sh"
for node_version in "$@"; do
    nvm install "$node_version"
done
nvm --version
bash "$installer_dir/../config/bash/install.sh"
