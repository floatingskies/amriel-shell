# Maintainer: float
# Arch and CachyOS package for the Amriel shell.
# Build: makepkg -si      Apply after install: amriel-install
pkgname=amriel-shell
pkgver=$(< "${startdir}/VERSION")
pkgrel=1
pkgdesc="Amriel shell: Niri + Noctalia dotfiles, plugin widgets and installer"
arch=('any')
url="https://github.com/floatingskies/amriel-shell"
license=('MIT')
depends=('noctalia' 'niri')
optdepends=(
    'python: blur and corner preset scripts'
    'xdg-utils: open the Niri and Noctalia manuals from the menu'
    'pacman-contrib: checkupdates for the Updates widget'
    'playerctl: MPRIS now playing in the Amriel media widget'
    'mpc: MPD clients (MangoAMP, ncmpc, rmpc) in the Amriel media widget'
    'mpv-mpris: mpv as an MPRIS player'
    'mpd-mpris: MPD as an MPRIS player'
    'plasma-browser-integration: browser YouTube as an MPRIS player'
)
install=amriel-shell.install
source=()
options=(!strip)

package() {
    install -d "$pkgdir/usr/share/amriel-shell"
    cp -a "$startdir/plugin" "$startdir/noctalia" "$startdir/niri" "$startdir/settings" \
        "$startdir/backgrounds" \
        "$startdir/README.md" "$startdir/CHANGELOG.md" "$startdir/VERSION" "$startdir/LICENSE" \
        "$startdir/install.sh" "$startdir/PKGBUILD" "$pkgdir/usr/share/amriel-shell/"
    install -Dm755 "$startdir/install.sh" "$pkgdir/usr/bin/amriel-install"
    install -Dm755 "$startdir/settings/amriel-blur" "$pkgdir/usr/bin/amriel-blur"
    install -Dm755 "$startdir/settings/amriel-corners" "$pkgdir/usr/bin/amriel-corners"
    install -Dm755 "$startdir/settings/amriel-doctor" "$pkgdir/usr/bin/amriel-doctor"
    install -Dm755 "$startdir/settings/amriel-aero" "$pkgdir/usr/bin/amriel-aero"
}
