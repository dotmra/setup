#!/usr/bin/env bash
set -euo pipefail
setup_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$setup_dir/lib/ubuntu.sh"

usage() {
    printf '%s\n' 'Usage: bash install.sh [git] [gh] [php:8.0 ... php:8.6] [composer] [nvm] [node:VERSION] [docker] [bash]'
}
if (( $# == 0 )) || [[ $1 == --help ]]; then
    usage
    exit 0
fi

declare -A selected=()
php_versions=()
node_versions=()
for component in "$@"; do
    case "$component" in
        git|gh|composer|nvm|docker|bash) ;;
        php:8.[0-6])
            [[ ${selected[$component]:-} ]] || php_versions+=("${component#php:}") ;;
        node:*)
            [[ ${component#node:} =~ ^(v?[0-9]+([.][0-9]+){0,2}|node|lts/\*)$ ]] || die "Invalid Node version: $component"
            [[ ${selected[$component]:-} ]] || node_versions+=("${component#node:}")
            selected[nvm]=1 ;;
        *) die "Unknown component: $component" ;;
    esac
    selected[$component]=1
done

run_step() {
    local label=$1 script=$2
    shift 2
    printf '\nInstalling %s\n' "$label"
    if ! bash "$setup_dir/$script" "$@"; then
        die "$label setup failed. You can retry this component independently."
    fi
}

for component in git gh; do
    if [[ ${selected[$component]:-} ]]; then
        run_step "$component" "installers/$component.sh"
    fi
done
for version in "${php_versions[@]}"; do
    run_step "PHP $version" "installers/php/$version.sh"
done
if [[ ${selected[composer]:-} ]]; then
    run_step Composer installers/composer.sh
fi
if [[ ${selected[nvm]:-} ]]; then
    run_step NVM installers/nvm.sh "${node_versions[@]}"
fi
if [[ ${selected[docker]:-} ]]; then
    run_step Docker installers/docker.sh
fi
if [[ ${selected[bash]:-} && ! ${selected[nvm]:-} ]]; then
    run_step Bash config/bash/install.sh
fi
