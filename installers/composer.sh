#!/usr/bin/env bash
set -euo pipefail
installer_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$installer_dir/../lib/ubuntu.sh"
require_ubuntu

(( $# <= 1 )) || die 'Usage: composer.sh [PHP_VERSION]'
if [[ $# == 1 ]]; then
    [[ $1 =~ ^8\.[0-6]$ ]] || die 'Expected a PHP version from 8.0 to 8.6.'
    php_cli="/usr/bin/php$1"
else
    php_cli=$(command -v php) || die 'Install PHP first.'
fi
[[ -x $php_cli ]] || die "PHP executable unavailable: $php_cli"
apt_refresh
apt_install ca-certificates curl
temp_dir=$(mktemp -d)
trap 'rm -rf -- "$temp_dir"' EXIT
download -o "$temp_dir/composer-setup.php" https://getcomposer.org/installer
expected=$(download https://composer.github.io/installer.sig)
actual=$(sha384sum "$temp_dir/composer-setup.php")
[[ $expected == "${actual%% *}" ]] || die 'Composer installer checksum mismatch.'
"$php_cli" "$temp_dir/composer-setup.php" --2 --install-dir="$temp_dir"
composer_version=$("$php_cli" "$temp_dir/composer.phar" --no-ansi --version)
[[ $composer_version == 'Composer version 2.'* ]] || die 'Expected Composer 2.'
"${root[@]}" install -m 0755 "$temp_dir/composer.phar" /usr/local/bin/composer
printf '%s\n' "$composer_version"
