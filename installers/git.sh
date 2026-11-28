#!/usr/bin/env bash
set -euo pipefail
installer_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$installer_dir/../lib/ubuntu.sh"
require_ubuntu

apt_refresh
apt_install git
git --version
