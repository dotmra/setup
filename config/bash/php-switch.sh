php-switch() {
    if [[ $# != 1 || ! $1 =~ ^8\.[0-6]$ ]]; then
        printf 'Usage: php-switch VERSION (8.0 through 8.6)\n' >&2
        return 2
    fi

    local version=$1 group target
    local -a groups=(php)
    for group in phpize php-config; do
        if [[ -x /usr/bin/$group$version ]] || update-alternatives --query "$group" >/dev/null 2>&1; then
            groups+=("$group")
        fi
    done
    for group in "${groups[@]}"; do
        target="/usr/bin/$group$version"
        if [[ ! -x $target ]] || ! update-alternatives --list "$group" 2>/dev/null | grep -Fx "$target" >/dev/null; then
            printf '%s is unavailable as an alternative. PHP was not switched.\n' "$target" >&2
            return 1
        fi
    done
    for group in "${groups[@]}"; do
        if ! sudo update-alternatives --set "$group" "/usr/bin/$group$version"; then
            printf 'Failed to set %s. Earlier alternatives may already have changed.\n' "$group" >&2
            return 1
        fi
    done
    php -v
}
