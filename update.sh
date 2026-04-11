#!/usr/bin/env bash
set -euo pipefail

update_package() {
  local package="$1"
  local version="$2"
  local pkgbuild="$package/PKGBUILD"
  local base_name="${package%-bin}"
  local is_bin=false

  [[ "$package" == *-bin ]] && is_bin=true

  if [[ "$version" =~ ^([0-9]+\.[0-9]+\.[0-9]+)-(beta|alpha|rc)\.([0-9]+)$ ]]; then
    local base_version="${BASH_REMATCH[1]}"
    local pre_num="${BASH_REMATCH[3]}"
    local pkgrel="0.$pre_num"
    local full_version="$version"

    if $is_bin; then
      local url="https://github.com/ErenayDev/$base_name/releases/download/v$full_version/$base_name-x86_64-unknown-linux-gnu-$full_version.tar.gz"
    else
      local url="https://github.com/ErenayDev/$package/archive/v$full_version.tar.gz"
    fi

    local hash
    hash=$(curl -sL "$url" | sha256sum | awk '{print $1}')

    sed -i "s/^pkgver=.*/pkgver=$base_version/" "$pkgbuild"
    sed -i "s/^pkgrel=.*/pkgrel=$pkgrel/" "$pkgbuild"
    sed -i "s|^source=.*|source=(\"$package-$full_version.tar.gz::$url\" \"LICENSE::https://raw.githubusercontent.com/ErenayDev/$base_name/v$full_version/LICENSE\")|" "$pkgbuild"
    sed -i "s/^sha256sums=.*/sha256sums=('$hash' 'SKIP')/" "$pkgbuild"
    sed -i "s/cd \"$package-\$pkgver\"/cd \"$package-$full_version\"/" "$pkgbuild"
  else
    if $is_bin; then
      local url="https://github.com/ErenayDev/$base_name/releases/download/v$version/$base_name-x86_64-unknown-linux-gnu-$version.tar.gz"
    else
      local url="https://github.com/ErenayDev/$package/archive/v$version.tar.gz"
    fi

    local hash
    hash=$(curl -sL "$url" | sha256sum | awk '{print $1}')

    sed -i "s/^pkgver=.*/pkgver=$version/" "$pkgbuild"
    sed -i "s/^pkgrel=.*/pkgrel=1/" "$pkgbuild"

    if $is_bin; then
      sed -i "s|^source=.*|source=(\"$package-$version.tar.gz::$url\" \"LICENSE::https://raw.githubusercontent.com/ErenayDev/$base_name/v$version/LICENSE\")|" "$pkgbuild"
      sed -i "s/^sha256sums=.*/sha256sums=('$hash' 'SKIP')/" "$pkgbuild"
    else
      sed -i "s|^source=.*|source=(\"$package-$version.tar.gz::$url\")|" "$pkgbuild"
      sed -i "s/^sha256sums=.*/sha256sums=('$hash')/" "$pkgbuild"
    fi
  fi

  cd "$package"
  makepkg --printsrcinfo > .SRCINFO
  cd ..

  git add "$package/"
  git commit -m "upgpkg: $package $version"
}

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <package> <version>"
  exit 1
fi

update_package "$1" "$2"
