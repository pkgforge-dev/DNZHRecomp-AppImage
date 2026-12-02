#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm sdl2-compat vulkan-headers imagemagick

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano libdecor-mini

echo "Getting app..."
echo "---------------------------------------------------------------"
case "$ARCH" in # they use X64 and ARM64 for the zip links
	x86_64)  zip_arch=Linux-X64-Release;;
	aarch64) zip_arch=Linux-ARM64-Release;;
esac
VERSION=$(wget -qO- "https://gitlab.com/api/v4/projects/sonicdcer%2FDNZHRecomp/releases?per_page=1" \
      | sed 's/[()",{} ]/\n/g' | grep -A2 '^tag_name$' | tail -n1)
ZIP_LINK="https://gitlab.com/api/v4/projects/sonicdcer%2FDNZHRecomp/packages/generic/dnzhrecompiled$(echo "${zip_arch%-Release}" | tr -d '-' | tr '[:upper:]' '[:lower:]')/${VERSION}/DNZHRecompiled-${VERSION}-${zip_arch}.zip"
echo "$VERSION" > ~/version
wget --retry-connrefused --tries=30 "$ZIP_LINK" -O /tmp/app.zip

mkdir -p ./AppDir/bin
bsdtar -xvf /tmp/app.zip -C .
bsdtar -xvf ./DNZHRecompiled.tar.gz -C ./AppDir/bin
wget -q -O ./AppDir/bin/recompcontrollerdb.txt https://raw.githubusercontent.com/mdqinc/SDL_GameControllerDB/master/gamecontrollerdb.txt

mkdir -p ./AppDir
curl -fsSL --retry 3 'https://gitlab.com/sonicdcer/DNZHRecomp/-/raw/main/icons/512.png?ref_type=heads' -o /tmp/icon.png
magick /tmp/icon.png -resize 512x512! -depth 8 -colors 256 -strip \
	-define png:compression-level=9 ./AppDir/.DirIcon
cp ./AppDir/.DirIcon ./AppDir/DNZHRecompiled.png
