#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/../../../lib/ubuntu.sh"

version=${1:-}
case "$version" in
    8.0) driver=5.11.1 ;;
    8.1|8.2) driver=5.12.0 ;;
    8.3) driver=5.13.3 ;;
    8.4|8.5|8.6) driver=5.14.0 ;;
    *) die 'Usage: mssql.sh PHP_VERSION [--check]' ;;
esac
(( $# == 1 )) || [[ $# == 2 && $2 == --check ]] || die 'Usage: mssql.sh PHP_VERSION [--check]'
require_ubuntu

# Use Microsoft's documented Ubuntu and PHP driver combinations.
case "$VERSION_ID:$driver" in
    22.04:*|24.04:5.13.3|24.04:5.14.0|20.04:5.11.1|20.04:5.12.0) ;;
    *) die "No validated SQL Server driver combination for PHP $version on Ubuntu $VERSION_ID." ;;
esac
[[ $(dpkg --print-architecture) == amd64 ]] || die 'SQL Server PHP setup currently targets Ubuntu amd64.'
[[ ${2:-} != --check ]] || exit 0

php_cli="/usr/bin/php$version"
php_config="/usr/bin/php-config$version"
[[ -x $php_cli && -x $php_config ]] || die "Install PHP $version CLI and development packages first."

extensions_load() {
    "$php_cli" -r 'exit(extension_loaded("sqlsrv") && extension_loaded("pdo_sqlsrv") && in_array("sqlsrv", PDO::getAvailableDrivers(), true) ? 0 : 1);'
}

if installed msodbcsql18 && extensions_load; then
    printf 'SQL Server extensions already load in PHP %s.\n' "$version"
    exit 0
fi

temp_dir=$(mktemp -d)
trap 'rm -rf -- "$temp_dir"' EXIT
apt_refresh
apt_install ca-certificates curl build-essential autoconf pkg-config unixodbc-dev

if ! installed msodbcsql18; then
    if ! apt-cache show msodbcsql18 >/dev/null 2>&1; then
        download -o "$temp_dir/microsoft-prod.deb" \
            "https://packages.microsoft.com/config/ubuntu/$VERSION_ID/packages-microsoft-prod.deb"
        "${root[@]}" dpkg -i "$temp_dir/microsoft-prod.deb"
        apt_refresh
    fi
    # Microsoft prompts for its license during installation.
    apt_install msodbcsql18
fi

if [[ $driver == 5.14.0 ]]; then
    apt_install git "php$version-curl" "php$version-mbstring" "php$version-xml" "php$version-zip"
    if ! gh attestation verify --help >/dev/null 2>&1; then
        bash "$(dirname -- "${BASH_SOURCE[0]}")/../../gh.sh"
    fi
    download -o "$temp_dir/pie.phar" https://github.com/php/pie/releases/latest/download/pie.phar
    gh attestation verify --owner php "$temp_dir/pie.phar"
fi

for module in sqlsrv pdo_sqlsrv; do
    if "$php_cli" -r 'exit(extension_loaded($argv[1]) ? 0 : 1);' "$module"; then
        continue
    fi
    if [[ $driver == 5.14.0 ]]; then
        "${root[@]}" "$php_cli" "$temp_dir/pie.phar" install --no-interaction --allow-non-interactive-project-install \
            --skip-enable-extension --with-phpize-path="/usr/bin/phpize$version" --with-php-config="$php_config" "microsoft/$module:$driver"
    else
        download -o "$temp_dir/$module.tgz" "https://pecl.php.net/get/$module-$driver.tgz"
        tar -xzf "$temp_dir/$module.tgz" -C "$temp_dir"
        (
            cd "$temp_dir/$module-$driver"
            "/usr/bin/phpize$version"
            ./configure --with-php-config="$php_config"
            make -j "$(nproc)"
            "${root[@]}" make install
        )
    fi

    priority=20
    [[ $module != pdo_sqlsrv ]] || priority=30
    ini="/etc/php/$version/mods-available/$module.ini"
    if [[ ! -e $ini ]]; then
        printf '; priority=%s\nextension=%s.so\n' "$priority" "$module" |
            "${root[@]}" tee "$ini" >/dev/null
    fi
    "${root[@]}" phpenmod -v "$version" "$module"
done

extensions_load || die "SQL Server extensions could not be loaded by PHP $version."
printf 'SQL Server extensions verified for PHP %s CLI. Reload PHP-FPM or Apache if used.\n' "$version"
