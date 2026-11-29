prepare_php_apt() (
    apt_refresh
    local codename=${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}
    case "$codename" in
        jammy|noble|resolute) ;;
        *) return 0 ;;
    esac

    local package_indexes temp_dir
    package_indexes=$(apt-get indextargets --format '$(URI)' 'Identifier: Packages')
    [[ $package_indexes != *"https://packages.sury.org/php/dists/$codename/main/binary-"* ]] || return 0

    printf 'Adding the Surý PHP APT repository for %s.\n' "$codename"
    if [[ ! -r /usr/share/keyrings/debsuryorg-archive-keyring.gpg ]]; then
        apt_install ca-certificates curl
        temp_dir=$(mktemp -d)
        trap 'rm -rf -- "$temp_dir"' EXIT
        download -o "$temp_dir/debsuryorg-archive-keyring.deb" https://packages.sury.org/debsuryorg-archive-keyring.deb
        "${root[@]}" dpkg -i "$temp_dir/debsuryorg-archive-keyring.deb"
    fi
    printf 'deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ %s main\n' "$codename" |
        "${root[@]}" tee /etc/apt/sources.list.d/setup-php.list >/dev/null
    apt_refresh
)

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
    prepare_php_apt
    if ! apt-get -s install "${packages[@]}" >/dev/null; then
        die "PHP $version packages are unavailable or have conflicting dependencies. Configure a compatible Ubuntu APT source and retry."
    fi
    apt_install "${packages[@]}"
    if (( with_mssql )); then
        bash "$installer_dir/ext/mssql.sh" "$version"
    fi
}
