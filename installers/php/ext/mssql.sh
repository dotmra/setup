#!/usr/bin/env bash
set -euo pipefail
lib_dir=$(dirname -- "${BASH_SOURCE[0]}")/../../../lib
source "$lib_dir/ubuntu.sh"
source "$lib_dir/php.sh"

version=${1:-}
[[ $version =~ ^8\.[0-6]$ ]] || die 'Usage: mssql.sh PHP_VERSION [--check]'
(( $# == 1 )) || [[ $# == 2 && $2 == --check ]] || die 'Usage: mssql.sh PHP_VERSION [--check]'
require_ubuntu

case "$VERSION_ID:$version" in
    20.04:8.[0-2]|22.04:8.[0-6]|24.04:8.[3-6]|26.04:8.[3-6]) ;;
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

verify_extensions() {
    extensions_load || die "SQL Server extensions could not be loaded by PHP $version."
    printf 'SQL Server extensions verified for PHP %s CLI. Reload PHP-FPM or Apache if used.\n' "$version"
}

if installed msodbcsql18 && extensions_load; then
    printf 'SQL Server extensions already load in PHP %s.\n' "$version"
    exit 0
fi

temp_dir=$(mktemp -d)
trap 'rm -rf -- "$temp_dir"' EXIT
prepare_php_apt

if ! installed msodbcsql18; then
    if ! apt-cache show msodbcsql18 >/dev/null 2>&1; then
        apt_install ca-certificates curl
        download -o "$temp_dir/microsoft-prod.deb" \
            "https://packages.microsoft.com/config/ubuntu/$VERSION_ID/packages-microsoft-prod.deb"
        "${root[@]}" dpkg -i "$temp_dir/microsoft-prod.deb"
        apt_refresh
    fi
    # Microsoft prompts for its license during installation.
    apt_install msodbcsql18
fi

if [[ $version == 8.[3-6] ]]; then
    apt_install "php$version-sqlsrv" "php$version-pdo-sqlsrv"
    extensions_load || "${root[@]}" phpenmod -v "$version" sqlsrv pdo_sqlsrv
    verify_extensions
    exit 0
fi

apt_install ca-certificates curl build-essential autoconf pkg-config unixodbc-dev
case "$version" in
    8.0) driver=5.11.1 ;;
    8.1|8.2) driver=5.12.0 ;;
esac

for module in sqlsrv pdo_sqlsrv; do
    if "$php_cli" -r 'exit(extension_loaded($argv[1]) ? 0 : 1);' "$module"; then
        continue
    fi
    download -o "$temp_dir/$module.tgz" "https://pecl.php.net/get/$module-$driver.tgz"
    tar -xzf "$temp_dir/$module.tgz" -C "$temp_dir"
    (
        cd "$temp_dir/$module-$driver"
        "/usr/bin/phpize$version"
        ./configure --with-php-config="$php_config"
        make -j "$(nproc)"
        "${root[@]}" make install
    )

    priority=20
    [[ $module != pdo_sqlsrv ]] || priority=30
    ini="/etc/php/$version/mods-available/$module.ini"
    if [[ ! -e $ini ]]; then
        printf '; priority=%s\nextension=%s.so\n' "$priority" "$module" |
            "${root[@]}" tee "$ini" >/dev/null
    fi
    "${root[@]}" phpenmod -v "$version" "$module"
done

verify_extensions
