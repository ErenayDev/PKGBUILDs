#!/usr/bin/env bash

set -euo pipefail

update_package() {
  local package="$1"
  local version="$2"

  cd "$package"
  sed -i "s/^pkgver=.*/pkgver=$version/" PKGBUILD
  updpkgsums
  makepkg --printsrcinfo >.SRCINFO
  cd ..
}

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <package> <version>"
  exit 1
fi

update_package "$1" "$2"
