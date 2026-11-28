install_php() {
    local version=$1
    shift
    local with_mssql=1
    if [[ ${1:-} == --without-mssql ]]; then
        with_mssql=0
        shift
    fi
    local extension
    local -a packages=("php$version-cli" "php$version-dev")
    for extension in "$@"; do
        packages+=("php$version-$extension")
    done

    require_ubuntu
    if (( with_mssql )); then
        bash "$installer_dir/ext/mssql.sh" "$version" --check
    fi
    apt_refresh
    if ! apt-get -s install "${packages[@]}" >/dev/null; then
        die "PHP $version packages are unavailable or have conflicting dependencies. Configure a compatible Ubuntu APT source and retry."
    fi
    apt_install "${packages[@]}"
    if (( with_mssql )); then
        bash "$installer_dir/ext/mssql.sh" "$version"
    fi
}
