#!/bin/bash

set -ouex pipefail

FEDORA_VERSION=$(rpm -E %fedora)

# On the staging branch (RAKUOS_STAGING=1, set via --build-arg from CI)
# install the staging os-release identity instead of the stable one, so
# staging images identify themselves as "RakuOS COSMIC Staging".
RAKUOS_RELEASE_PKG="rakuos-release-cosmic"
if [ "${RAKUOS_STAGING:-0}" = "1" ]; then
    RAKUOS_RELEASE_PKG="rakuos-release-cosmic-staging"
fi

# Same for RakuOS System: staging images install its -staging build (from
# rakuos-system's staging branch), which provides the stable name.
RAKUOS_SYSTEM_PKG="rakuos-system-cosmic"
if [ "${RAKUOS_STAGING:-0}" = "1" ]; then
    RAKUOS_SYSTEM_PKG="rakuos-system-staging-cosmic"
fi

# And for the Software Center and the Welcome app.
RAKUOS_SOFTWARE_PKG="rakuos-software-cosmic"
RAKUOS_WELCOME_PKG="rakuos-welcome-cosmic"
if [ "${RAKUOS_STAGING:-0}" = "1" ]; then
    RAKUOS_SOFTWARE_PKG="rakuos-software-staging-cosmic"
    RAKUOS_WELCOME_PKG="rakuos-welcome-staging-cosmic"
fi

# Terra ships disabled by default (third-party repos are opt-in), so enable
# it here in case any packages below come from Terra; post-build.sh disables
# it again before the image is finalized.
rum config-manager --default --set-enabled terra
# RPM Fusion is disabled in the base image too; turn its default repos back
# on (the list base post-build.sh recorded). post-build.sh disables them again.
rum config-manager --default --set-enabled $(cat /usr/share/rakuos/rpmfusion-default-repos)

## Install packages
rum install -y \
  --exclude=noctalia* --skip-broken --skip-unavailable \
  cosmic-edit \
  cosmic-applet-clippy-land \
  cosmic-ext-applet-logomenu \
  cosmic-ext-applet-sysinfo \
  cosmic-ext-calculator \
  cosmic-ext-camera \
  cosmic-viewer \
  cosmic-ext-storage \
  cosmic-ext-xcalendar \
  cosmic-monitor \
  cosmic-player \
  cosmic-reader \
  cosmic-session \
  cosmic-ext-applet-workspace-icons \
  cutecosmic-qt6 \
  NetworkManager-openvpn-gnome \
  NetworkManager-strongswan-gnome \
  ${RAKUOS_RELEASE_PKG} \
  ${RAKUOS_SOFTWARE_PKG} \
  ${RAKUOS_SYSTEM_PKG} \
  ${RAKUOS_WELCOME_PKG} \
  system-config-printer

## The whole Colloid icon pack (every colorscheme and folder color, the Light
## versions). rakuos-branding only brings Colloid and Colloid-Dark; the full
## pack is opt-in on Origami, so it is installed here, per desktop image.
rum install -y rakuos-icon-theme-full

## Remove packages
rum remove -y google-noto-color-emoji-fonts

## Emoji Cosmic Terminal fix
mkdir -p /usr/share/fonts/google-noto-color-emoji-fonts && \
curl -fLo /usr/share/fonts/google-noto-color-emoji-fonts/NotoColorEmoji.ttf "https://github.com/googlefonts/noto-emoji/raw/main/2D/fonts/NotoColorEmoji.ttf" && \
fc-cache -f /usr/share/fonts/google-noto-color-emoji-fonts

## Remove Fedora Wallpapers
rm -rf /usr/share/backgrounds/fedora-workstation
rm -rf /usr/share/backgrounds/images
rm -rf /usr/share/backgrounds/cosmic
rm -rf /usr/share/wallpapers/Next
rm -rf /usr/share/backgrounds/f${FEDORA_VERSION}
rm -f /usr/share/backgrounds/default.jxl
rm -f /usr/share/backgrounds/default-dark.jxl
rm -f /usr/share/backgrounds/default.xml

## Enable COSMIC Flatpak repo
#flatpak remote-add --if-not-exists cosmic https://apt.pop-os.org/cosmic/cosmic.flatpakrepo

## Enable Services
systemctl enable cosmic-greeter.service

## Enable user service
#systemctl enable --global cosmic-flux-daemon.service
