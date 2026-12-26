# My niri dotfiles with DMS

---

## Showcase

https://github.com/user-attachments/assets/9dc9ab6c-8d8a-4e98-a2fc-0bb286a86cf4

---

## Quick Install:

> [!WARNING]
> Don't run random scripts blindly
> Always verify PKGBUILDs and bash scripts

Manual and scripted install are meant to be installed on a new system.
I recommend you do the manual install on a pre-existing arch system.

```bash
git clone https://github.com/seraphicfae/niri-dotfiles
cd niri-dotfiles
./setup.sh
```

---

## Manual Install: (Advanced users)

### Dependencies

```bash
sudo pacman -S \
alacritty adw-gtk-theme base-devel breeze ddcutil dms fastfetch \
ffmpegthumbnailer fish imagemagick imv inter-font libnotify ly \
matugen mpv niri noto-fonts-cjk noto-fonts-emoji papirus-icon-theme \
starship ttf-jetbrains-mono-nerd wl-clipboard xdg-desktop-portal-gnome \
xwayland-satellite zed
```

```bash
git clone https://aur.archlinux.org/qtengine
git -C qtengine apply ../0001-do-not-build-qt5.patch
makepkg -si -D qtengine
```

#### Steps

```bash
cd niri-dotfiles

cp -r .config/* "$HOME/.config/"

cp -r .local/share/* "$HOME/.local/share/"

cp -r .local/state/* "$HOME/.local/state/"

cp -r Pictures/* "$HOME/Pictures"

gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
gsettings set org.gnome.desktop.interface font-name 'Inter 11'
gsettings set org.gnome.desktop.interface cursor-theme 'breeze_cursors'
gsettings set org.gnome.desktop.interface cursor-size '24'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gtk.gtk4.Settings.FileChooser show-hidden true
gsettings set org.gtk.gtk4.Settings.FileChooser sort-directories-first true
ln -sf /usr/share/themes/adw-gtk3/gtk-4.0/libadwaita.css "$HOME/.config/gtk-4.0/"

sudo mkdir -p /root/.config /root/.local/share/color-schemes
sudo ln -sf "$HOME/.config/qtengine/" /root/.config/
sudo ln -sf "$HOME/.local/share/color-schemes/DankMatugenDark.colors" /root/.local/share/color-schemes/
```

#### Finalizing

```bash
sudo systemctl enable ly@tty2

systemctl --user add-wants niri.service dms.service

chsh -s /usr/bin/fish
```

---

## FAQ / Common Issues

**Note for Cachyos** \
Due to CachyOS using a mix of custom repos for packages, \
it's likely to not work well with the script. Use at your own risk.

**The screen recording keybind isn't working!** \
Install wl-screenrec via cargo or the AUR.

**My screen is grey/there's no wallpaper!** \
Press `Super + W` and choose which wallpaper you want!

**My Display Manager is black/can't log in** \
This is likely due to multiple display managers active (Sddm, Greeter, etc). \
Press `alt + ctrl + f3` to switch to a different tty, and disable your old display manager.
