# Copy this file to ~/.config/setup/bash/local.sh and adapt it.
source "$HOME/.config/setup/bash/aliases.sh"

# An alias from an older .bash_aliases would otherwise shadow the function.
unalias update update-kraken 2>/dev/null || true

update() {
    sudo apt-get update &&
        sudo apt-get upgrade -y &&
        sudo apt-get autoremove -y &&
        update-kraken
}

update-kraken() (
    local status current candidate temp_dir
    status=$(dpkg-query -W -f='${Status}' gitkraken 2>/dev/null) || return 0
    [[ $status == 'install ok installed' ]] || return 0
    [[ $(dpkg --print-architecture) == amd64 ]] || {
        printf 'The GitKraken updater targets amd64 packages.\n' >&2
        return 1
    }
    current=$(dpkg-query -W -f='${Version}' gitkraken) || return
    temp_dir=$(mktemp -d) || return
    trap 'rm -rf -- "$temp_dir"' EXIT
    wget -q --show-progress -O "$temp_dir/gitkraken.deb" \
        https://api.gitkraken.dev/releases/production/linux/x64/active/gitkraken-amd64.deb || return
    [[ $(dpkg-deb -f "$temp_dir/gitkraken.deb" Package) == gitkraken ]] || return 1
    candidate=$(dpkg-deb -f "$temp_dir/gitkraken.deb" Version) || return
    if dpkg --compare-versions "$candidate" gt "$current"; then
        chmod 0755 "$temp_dir" || return
        sudo apt-get install --only-upgrade -y "$temp_dir/gitkraken.deb"
    fi
)
