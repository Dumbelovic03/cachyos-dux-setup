# With no arguments, update repositories and both Flatpak installations.
paru() {
    if [ "$#" -eq 0 ]; then
        sudo pacman -Syu && flatpak update --user && flatpak update --system
    else
        command paru --repo "$@"
    fi
}
