install_php() {
    local version=$1
    shift
    local extension
    local -a packages=("php$version-cli" "php$version-dev")
    for extension in "$@"; do
        packages+=("php$version-$extension")
    done

    require_ubuntu
    bash "$installer_dir/ext/mssql.sh" "$version" --check
    apt_refresh
    if ! apt-get -s install "${packages[@]}" >/dev/null; then
        die "PHP $version packages are unavailable or have conflicting dependencies. Configure a compatible Ubuntu APT source and retry."
    fi
    apt_install "${packages[@]}"
    bash "$installer_dir/ext/mssql.sh" "$version"
}
