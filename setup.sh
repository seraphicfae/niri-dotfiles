#!/usr/bin/env bash

# Creator : Mei Mei | https://github.com/seraphicfae/niri-dotfiles
# idiot proof install script. Feel free to adapt for your own dotfiles

# ────────────────[ Top Level Functions ]────────────────

fail() { printf "\e[1;31m[  NO  ] %s \e[0m\n" "$@"; }
okay() { printf "\e[1;32m[  OK  ] %s \e[0m\n" "$@"; }
warn() { printf "\e[1;33m[  !!  ] %s \e[0m\n" "$@"; }
info() { printf "\e[1;34m[  ..  ] %s \e[0m\n" "$@"; }
ask() { printf "\e[1;35m[  ??  ] %s \e[0m " "$@"; }

dotfiles_directory="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log_file="${dotfiles_directory}/$(date +%Y%m%d%H%M%S).log"
export PATH="$HOME/.local/bin:$PATH"
exec > >(tee -a "$log_file") 2>&1

# ────────────────[ Package Installation ]────────────────
sleep 2
clear
cat <<"EOF"
██████╗  █████╗  ██████╗██╗  ██╗ █████╗  ██████╗ ███████╗    ██╗███╗   ██╗███████╗████████╗ █████╗ ██╗     ██╗
██╔══██╗██╔══██╗██╔════╝██║ ██╔╝██╔══██╗██╔════╝ ██╔════╝    ██║████╗  ██║██╔════╝╚══██╔══╝██╔══██╗██║     ██║
██████╔╝███████║██║     █████╔╝ ███████║██║  ███╗█████╗      ██║██╔██╗ ██║███████╗   ██║   ███████║██║     ██║
██╔═══╝ ██╔══██║██║     ██╔═██╗ ██╔══██║██║   ██║██╔══╝      ██║██║╚██╗██║╚════██║   ██║   ██╔══██║██║     ██║
██║     ██║  ██║╚██████╗██║  ██╗██║  ██║╚██████╔╝███████╗    ██║██║ ╚████║███████║   ██║   ██║  ██║███████╗███████╗
╚═╝     ╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝    ╚═╝╚═╝  ╚═══╝╚══════╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚══════╝
EOF

declare -a packages=(
    alacritty adw-gtk-theme base-devel breeze ddcutil dms fastfetch
    ffmpegthumbnailer fish imagemagick imv inter-font libnotify ly
    matugen mpv niri noto-fonts-cjk noto-fonts-emoji papirus-icon-theme
    qt6-wayland starship ttf-jetbrains-mono-nerd wl-clipboard
    xdg-desktop-portal-gnome xwayland-satellite zed
)

mapfile -t packages < <(pacman -T "${packages[@]}")
if ((${#packages[@]})); then
    info "Missing packages:"
    printf '%s\n' "${packages[@]}"

    while true; do
        read -r -n 1 -p "$(ask "Install missing packages? [Y/n]")" input
        echo
        case "${input:-y}" in
        [Yy])
            sudo pacman -S "${packages[@]}"
            git clone https://aur.archlinux.org/qtengine
            sed -i \
              -e '/kconfigwidgets5/d' \
              -e '/kiconthemes5/d' \
              -e '/qt5-base/d' \
              -e '/-DQT5_PLUGINDIR/d' \
              -e '/-DCMAKE_BUILD_TYPE=Release/a\    -DBUILD_QT5=OFF' \
              "$dotfiles_directory/qtengine/PKGBUILD"
            cd "$dotfiles_directory"/qtengine
            makepkg -si
            cd "$dotfiles_directory"
            okay "Packages installed."
            break
            ;;
        [Nn])
            warn "Skipped. Your system will not work correctly."
            break
            ;;
        *) echo "Please enter either [Y] or [N]." ;;
        esac
    done
else
    okay "No packages to install."
fi

# ────────────────[ Dotfile Installation ]────────────────
sleep 2
clear
cat <<"EOF"
██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗    ██╗███╗   ██╗███████╗████████╗ █████╗ ██╗     ██╗
██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝    ██║████╗  ██║██╔════╝╚══██╔══╝██╔══██╗██║     ██║
██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗      ██║██╔██╗ ██║███████╗   ██║   ███████║██║     ██║
██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝      ██║██║╚██╗██║╚════██║   ██║   ██╔══██║██║     ██║
██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗    ██║██║ ╚████║███████║   ██║   ██║  ██║███████╗███████╗
╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝    ╚═╝╚═╝  ╚═══╝╚══════╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚══════╝
EOF

declare -a dotfiles=(
    .config .local Pictures
)

while true; do
    read -r -n 1 -p "$(ask "Download extra wallpapers? [y/N]")" input
    echo
    case "${input:-n}" in
    [Yy])
        if [[ -d "$HOME/Pictures/wallpapers/.git" ]]; then
            git -C "$HOME/Pictures/wallpapers" pull
        else
            mkdir -p "$HOME/Pictures/wallpapers"
            git clone --depth 1 "https://github.com/seraphicfae/wallpapers.git" "$HOME/Pictures/wallpapers"
        fi
        break
        ;;
    [Nn])
        info "Skipping wallpaper download."
        break
        ;;
    *) echo "Please enter either [Y] or [N]." ;;
    esac
done

while true; do
    read -r -n 1 -p "$(ask "Copy dotfiles to your directories? [Y/n]")" input
    echo
    case "${input:-y}" in
    [Yy])
        for folder in "${dotfiles[@]}"; do
            source="$dotfiles_directory/$folder"
            destination="$HOME/$folder"
            if [ -d "$source" ]; then
                mkdir -p "$destination"
                info "Syncing $folder..."
                cp -rfu "$source/." "$destination/"
            else
                warn "Source folder $source does not exist, skipping."
            fi
        done

        info "Setting up GTK 4.0..."
        gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'
        gsettings set org.gnome.desktop.interface icon-theme 'Papirus'
        gsettings set org.gnome.desktop.interface font-name 'Inter 11'
        gsettings set org.gnome.desktop.interface cursor-theme 'breeze_cursors'
        gsettings set org.gnome.desktop.interface cursor-size '24'
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
        gsettings set org.gtk.gtk4.Settings.FileChooser show-hidden true
        gsettings set org.gtk.gtk4.Settings.FileChooser sort-directories-first true
        ln -sf /usr/share/themes/adw-gtk3/gtk-4.0/libadwaita.css "$HOME/.config/gtk-4.0/"
        okay "GTK 4 set!"
        break
        ;;
    [Nn])
        warn "Skipping copying dotfiles. Your configuration will not work."
        break
        ;;
    *) echo "Please enter either [Y] or [N]." ;;
    esac
done

# ────────────────[ Services and Setup ]────────────────
sleep 2
clear
cat <<"EOF"
███████╗███████╗██████╗ ██╗   ██╗██╗ ██████╗███████╗███████╗
██╔════╝██╔════╝██╔══██╗██║   ██║██║██╔════╝██╔════╝██╔════╝
███████╗█████╗  ██████╔╝██║   ██║██║██║     █████╗  ███████╗
╚════██║██╔══╝  ██╔══██╗╚██╗ ██╔╝██║██║     ██╔══╝  ╚════██║
███████║███████╗██║  ██║ ╚████╔╝ ██║╚██████╗███████╗███████║
╚══════╝╚══════╝╚═╝  ╚═╝  ╚═══╝  ╚═╝ ╚═════╝╚══════╝╚══════╝
EOF

declare -a services=(
    ly@tty2
)
declare -a user_services=(
    dms
)

while true; do
    read -r -n 1 -p "$(ask "Start services and configure environment? [Y/n]")" input
    echo
    case "${input:-y}" in
    [Yy])
        info "Starting to enable ${services[@]}"
        for service in "${services[@]}"; do
            sudo systemctl enable "${service}.service" && okay "${service} enabled."
        done

        info "Linking ${user_services[@]} to niri.service "
        for user_service in "${user_services[@]}"; do
            systemctl --user add-wants niri.service "${user_service}.service" && okay "${user_service} linked."
        done

        if command -v fish &>/dev/null; then
            if [[ "$SHELL" != "/usr/bin/fish" ]]; then
                info "Setting Fish as default shell..."
                chsh -s /usr/bin/fish "$USER"
                okay "Fish set."
            else
                info "Fish is already default."
            fi
        else
            warn "Fish not found."
        fi

        okay "Services and environment configuration complete!"
        break
        ;;
    [Nn])
        warn "Configuration skipped."
        break
        ;;
    *) echo "Please enter either [Y] or [N]." ;;
    esac
done

# ────────────────[ Skip Me ]────────────────
sleep 2
clear
cat <<"EOF"
███████╗██╗  ██╗██╗██████╗     ███╗   ███╗███████╗
██╔════╝██║ ██╔╝██║██╔══██╗    ████╗ ████║██╔════╝
███████╗█████╔╝ ██║██████╔╝    ██╔████╔██║█████╗
╚════██║██╔═██╗ ██║██╔═══╝     ██║╚██╔╝██║██╔══╝
███████║██║  ██╗██║██║         ██║ ╚═╝ ██║███████╗
╚══════╝╚═╝  ╚═╝╚═╝╚═╝         ╚═╝     ╚═╝╚══════╝
EOF

declare -a packages=(
    apparmor chipass discord gamemode gnome-keyring flatpak fwupd
    helix kid3 pacman-contrib plymouth pnpm power-profiles-daemon
    qbittorrent reflector rustup rsync snap-pac
)
declare -a appman_packages=(
    helium eglantine elyprismlauncher
)
declare -a flathub_packages=(
    com.github.tchx84.Flatseal com.valvesoftware.Steam
    app.rufin.rufin org.localsend.localsend_app
)
declare -a services=(
    auditd apparmor reflector.timer fstrim.timer paccache.timer
    snapper-cleanup.timer snapper-timeline.timer systemd-oomd
    power-profiles-daemon
)
declare -a user_services=(
    gnome-keyring-daemon.service plasma-polkit-agent.service
)

mapfile -t packages < <(pacman -T "${packages[@]}" 2>/dev/null)
if ((${#packages[@]})); then
    info "The following optional packages are missing:"
    printf '%s\n' "${packages[@]}"
else
    info "All optional packages already installed."
fi

while true; do
    read -r -n 1 -p "$(warn "!DO NOT ACCEPT! These changes are for me. [y/N]")" input
    echo
    case "${input:-n}" in
    [Yy])
        info "Enabling Color output and ILoveCandy in /etc/pacman.conf..."
        grep -q '^Color' /etc/pacman.conf || sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
        grep -q '^ILoveCandy' /etc/pacman.conf || sudo sed -i '/^Color/a ILoveCandy' /etc/pacman.conf

        info "Setting up AppMan and its packages"
        if command -v appman &>/dev/null; then
            info "AppMan is already installed."
        else
            info "Downloading the AppMan script..."
            curl -L https://raw.githubusercontent.com/ivan-hc/AM/refs/heads/main/APP-MANAGER -o "$HOME/.local/bin/appman"
            chmod +x "$HOME/.local/bin/appman"
        fi
        mkdir -p "$HOME/.config/appman"
        [ -f "$HOME/.config/appman/appman-config" ] || echo "$HOME/.local/share/AM/apps" | tee "$HOME/.config/appman/appman-config"
        appman -i "${appman_packages[@]}"
        appman --icons --all

        info "Installing arch packages, flatpaks and starting systemd services..."
        sudo pacman -S "${packages[@]}"
        flatpak install -y flathub "${flathub_packages[@]}"
        sudo systemctl enable "${services[@]}"
        systemctl --user add-wants niri.service "${user_services[@]}"

        info "Setting up Plymouth boot splash, AppArmor, and AMD tweaks..."
        sudo mkdir -p /etc/cmdline.d
        grep -q 'plymouth' /etc/mkinitcpio.conf || sudo sed -i 's/udev autodetect/udev plymouth autodetect/' /etc/mkinitcpio.conf
        [ -f /etc/cmdline.d/plymouth.conf ] || echo 'quiet splash' | sudo tee /etc/cmdline.d/plymouth.conf
        [ -f /etc/cmdline.d/apparmor.conf ] || echo 'lsm=landlock,lockdown,yama,integrity,apparmor,bpf' | sudo tee /etc/cmdline.d/apparmor.conf
        [ -f /etc/cmdline.d/amd-pstate.conf ] || echo 'amd_pstate=active' | sudo tee /etc/cmdline.d/amd-pstate.conf
        sudo plymouth-set-default-theme -R bgrt

        info "Configuring reflector settings..."
        printf '%s\n' \
            '--save /etc/pacman.d/mirrorlist' \
            '--protocol https' \
            '--country US' \
            '--latest 10' \
            '--sort rate' |
            sudo tee /etc/xdg/reflector/reflector.conf >/dev/null

        info "Making bookmarks for Nautilus..."
        printf '%s\n' \
            "file://"$HOME"/Documents Documents" \
            "file://"$HOME"/Downloads Downloads" \
            "file://"$HOME"/Games Games" \
            "file://"$HOME"/Music Music" \
            "file://"$HOME"/Pictures Pictures" \
            "file://"$HOME"/Projects Projects" \
            "file://"$HOME"/Videos Videos" |
            tee "$HOME/.config/gtk-3.0/bookmarks" >/dev/null

        info "Configuring DNS for Cloudflare..."
        sudo mkdir -p /etc/systemd/resolved.conf.d
        printf '%s\n' \
            '[Resolve]' \
            'DNS=1.1.1.1' \
            'FallbackDNS=9.9.9.9' \
            'DNSSEC=yes' \
            'DNSOverTLS=yes' |
            sudo tee /etc/systemd/resolved.conf.d/dns.conf >/dev/null

        info "Setting up autostart apps..."
        mkdir -p "$HOME/.config/autostart"
        ln -sf "/var/lib/flatpak/exports/share/applications/com.valvesoftware.Steam.desktop" "$HOME/.config/autostart"
        ln -sf "$HOME/.local/share/applications/helium-AM.desktop" "$HOME/.config/autostart"
        ln -sf "/usr/share/applications/discord.desktop" "$HOME/.config/autostart"
        sudo desktop-file-edit --set-key Exec --set-value '/usr/bin/discord discord://-/channels/@me' /usr/share/applications/discord.desktop

        info "Copying Helix and Qt config for root..."
        sudo mkdir -p /root/.config
        sudo cp -r "$HOME/.config/helix" /root/.config
        sudo cp -r "$HOME/.config/qtengine" /root/.config

        info "Setting up ~/.cache as a BTRFS subvolume..."
        bash
        rm -rf "$HOME/.cache"
        sudo btrfs subvolume create "$HOME/.cache"
        sudo chown $USER:$USER "$HOME/.cache"

        if command -v vencordinstaller &>/dev/null; then
            info "Vencord installer is already downloaded."
        else
            info "Downloading Vencord installer..."
            curl -L https://github.com/Vendicated/VencordInstaller/releases/latest/download/VencordInstallerCli-Linux -o "$HOME/.local/bin/vencordinstaller"
            chmod +x "$HOME/.local/bin/vencordinstaller"
        fi

        info "Creating template file, symlinkng KColorScheme as kdeglobals, and making an shell aliases..."
        mkdir -p "$HOME/Templates"
        touch "$HOME/Templates/new"
        ln -sf "$HOME/.local/share/color-schemes/DankMatugenDark.colors" "$HOME/.config/kdeglobals"
        alias ssh='ssh -F ~/.config/ssh/config'
        alias flatpak-build='flatpak run org.flatpak.Builder --install build-directory --user --force-clean'
        funcsave ssh
        funcsave flatpak-build
        okay "Done!"
        break
        ;;
    [Nn])
        okay "Skipping optional tweaks and packages."
        break
        ;;
    *) echo "Please enter either [Y] or [N]." ;;
    esac
done

# ────────────────[ Reboot ]────────────────
sleep 2
clear
cat <<"EOF"
██████╗  ██████╗ ███╗   ██╗███████╗██╗
██╔══██╗██╔═══██╗████╗  ██║██╔════╝██║
██║  ██║██║   ██║██╔██╗ ██║█████╗  ██║
██║  ██║██║   ██║██║╚██╗██║██╔══╝  ╚═╝
██████╔╝╚██████╔╝██║ ╚████║███████╗██╗
╚═════╝  ╚═════╝ ╚═╝  ╚═══╝╚══════╝╚═╝
EOF

while true; do
    read -r -n 1 -p "$(ask "Would you like to reboot now? [Y/n]")" input
    echo
    case "${input:-y}" in
    [Yy])
        info "Rebooting system..."
        sudo systemctl reboot
        ;;
    [Nn])
        okay "Setup complete! It is recommend you reboot before using your new system."
        break
        ;;
    *) echo "Please enter either [Y] or [N]." ;;
    esac
done
