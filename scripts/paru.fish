function paru --description 'Repo-only paru, plus Flatpak update with no arguments'
    if test (count $argv) -eq 0
        sudo pacman -Syu; and flatpak update --user; and flatpak update --system
    else
        command paru --repo $argv
    end
end
