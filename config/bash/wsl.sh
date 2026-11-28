if [[ -n ${WSL_DISTRO_NAME:-} || -n ${WSL_INTEROP:-} ]] && command -v explorer.exe >/dev/null; then
    alias open='explorer.exe .'
fi
