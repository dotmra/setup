#!/usr/bin/env bash
set -euo pipefail
installer_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$installer_dir/../../lib/ubuntu.sh"
source "$installer_dir/../../lib/php.sh"

(( $# == 0 )) || die 'This installer takes no arguments.'
install_php 8.2 curl mbstring xml zip intl mysql sqlite3 bcmath
