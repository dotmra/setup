die() {
    printf 'setup: %s\n' "$*" >&2
    exit 1
}

require_ubuntu() {
    [[ -r /etc/os-release ]] || die 'Ubuntu is required.'
    . /etc/os-release
    [[ $ID == ubuntu && -n ${VERSION_ID:-} ]] || die 'Ubuntu is required.'
    if (( EUID == 0 )); then
        root=()
    else
        command -v sudo >/dev/null || die 'sudo is required.'
        root=(sudo)
    fi
}

apt_install() {
    "${root[@]}" apt-get install -y "$@"
}

apt_refresh() {
    "${root[@]}" apt-get update
}

installed() {
    [[ $(dpkg-query -W -f='${Status}' "$1" 2>/dev/null) == 'install ok installed' ]]
}

download() {
    curl --fail --silent --show-error --location --retry 2 "$@"
}
