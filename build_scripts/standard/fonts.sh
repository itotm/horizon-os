#!/bin/bash
set -oue pipefail

FONT_PACKAGES=(
    abattis-cantarell-fonts
    adobe-source-sans-pro-fonts
    adobe-source-serif-pro-fonts
    adwaita-sans-fonts
    alerque-libertinus-fonts
    cascadia-code-fonts
    cascadia-mono-fonts
    dejavu-sans-fonts
    fira-code-fonts
    fontawesome-fonts-all
    google-roboto-fonts
    intel-one-mono-fonts
    jetbrains-mono-fonts
    lato-fonts
    liberation-fonts-all
    open-sans-fonts
    rsms-inter-fonts
    stix-fonts
)
dnf5 -y install "${FONT_PACKAGES[@]}"

TERRA_FONT_PACKAGES=(
    cleartype-calibri-fonts
    cleartype-cambria-fonts
    cleartype-candara-fonts
    cleartype-constantia-fonts
    cleartype-corbel-fonts
    ms-core-andale-fonts
    ms-core-arial-fonts
    ms-core-courier-fonts
    ms-core-georgia-fonts
    ms-core-impact-fonts
    ms-core-tahoma-fonts
    ms-core-times-fonts
    ms-core-trebuchet-fonts
    ms-core-verdana-fonts
    ms-core-webdings-fonts
)

# "45", or "rawhide" on Rawhide, as Terra names its repositories. dnf expands
# $releasever in the repository URL but not in the key URL.
RELEASEVER=$(dnf5 --dump-variables | sed -n 's/^releasever = //p')
dnf5 -y install \
    --repofrompath "terra,https://repos.fyralabs.com/terra${RELEASEVER}" \
    --setopt=terra.gpgcheck=1 \
    --setopt="terra.gpgkey=https://repos.fyralabs.com/terra${RELEASEVER}/key.asc" \
    "${TERRA_FONT_PACKAGES[@]}"

# Selawik: Microsoft's open-source, metric-compatible stand-in for Segoe UI.
# The release zip also carries eot/svg/woff web copies; only the TTFs are kept.
curl -fsSL --retry 3 -o /tmp/selawik.zip \
    https://github.com/microsoft/Selawik/releases/download/1.01/Selawik_Release.zip
echo "3f62c51e05e3b5a1e6241cf92a371f0be2ea1183aa87b30718bbd40832a8d423  /tmp/selawik.zip" | sha256sum -c -
unzip -j /tmp/selawik.zip '*.ttf' -d /usr/share/fonts/selawik

# Documents and web pages asking for Segoe UI get Selawik. binding="same"
# makes it a metric alias, like Liberation for Arial in 30-metric-aliases.conf;
# Windows ships the lighter and semibold cuts as separate families, and so does
# Selawik, so each one is mapped to its counterpart.
cat > /usr/share/fontconfig/conf.avail/30-selawik-segoe-ui.conf <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <alias binding="same">
    <family>Segoe UI</family>
    <accept><family>Selawik</family></accept>
  </alias>
  <alias binding="same">
    <family>Segoe UI Light</family>
    <accept><family>Selawik Light</family></accept>
  </alias>
  <alias binding="same">
    <family>Segoe UI Semilight</family>
    <accept><family>Selawik Semilight</family></accept>
  </alias>
  <alias binding="same">
    <family>Segoe UI Semibold</family>
    <accept><family>Selawik Semibold</family></accept>
  </alias>
</fontconfig>
EOF
ln -s /usr/share/fontconfig/conf.avail/30-selawik-segoe-ui.conf /etc/fonts/conf.d/

# Latin Modern: only the 72 OTF files are taken out of Fedora's texlive-lm.
# Installing it would pull in texlive-base, luatex and Perl (~87 MiB instead of
# ~7 MiB). The files are the same GUST publishes, but its server is often down.
dnf5 download --destdir=/tmp texlive-lm
rpm2cpio /tmp/texlive-lm-*.rpm | cpio -idm --quiet -D /tmp '*.otf'
install -Dm644 -t /usr/share/fonts/latin-modern \
    /tmp/usr/share/texlive/texmf-dist/fonts/opentype/public/lm/*.otf
