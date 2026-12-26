#!/bin/bash
# Build the glow binary packages (.deb), one per architecture for every suite,
# from upstream's release tarballs.
#
# Upstream's Linux builds are static Go binaries (no libc dependency), so one
# package per architecture installs and runs on every suite. Each tarball
# nests everything in glow_<ver>_Linux_<arch>/ and ships the man page and the
# bash/fish/zsh completions next to the binary.
#
# Produces: glow_<ver>-<build>~gaofn_<arch>.deb
#
# Usage: ./build_debian.sh <glow_version> <build_version> [amd64|arm64|i386|armhf|all]
set -euo pipefail

glow_VERSION="${1:-}"
BUILD_VERSION="${2:-}"
ARCH="${3:-all}"

if [ -z "$glow_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <glow_version> <build_version> [architecture]" >&2
    echo "Example: $0 3.1.0 1 all" >&2
    echo "Supported architectures: amd64, arm64, i386, armhf, all" >&2
    exit 1
fi

# Debian architecture -> upstream asset arch (glow_<ver>_Linux_<x>.tar.gz)
get_upstream_arch() {
    case "$1" in
        amd64) echo "x86_64" ;;
        arm64) echo "arm64" ;;
        i386)  echo "i386" ;;
        armhf) echo "arm" ;;
        *) echo "" ;;
    esac
}

build_architecture() {
    local build_arch=$1 up dir
    up=$(get_upstream_arch "$build_arch")
    if [ -z "$up" ]; then
        echo "❌ Unsupported architecture: $build_arch (glow-debian ships amd64, arm64, i386, armhf)" >&2
        return 1
    fi
    dir="glow-linux-${build_arch}"

    echo "Building for architecture: $build_arch"
    rm -rf "$dir" && mkdir "$dir"
    if ! wget -q "https://github.com/charmbracelet/glow/releases/download/v${glow_VERSION}/glow_${glow_VERSION}_Linux_${up}.tar.gz" -O "$dir.tar.gz"; then
        echo "❌ Failed to download glow_${glow_VERSION}_Linux_${up}.tar.gz" >&2
        return 1
    fi
    tar -xzf "$dir.tar.gz" -C "$dir" --strip-components=1
    rm -f "$dir.tar.gz"
    for f in glow manpages/glow.1.gz completions/glow.bash completions/glow.fish completions/glow.zsh; do
        if [ ! -f "$dir/$f" ]; then
            echo "❌ Unexpected tarball layout: $f not found in glow_${glow_VERSION}_Linux_${up}.tar.gz" >&2
            return 1
        fi
    done

    # One package for every suite; ~gaofn keeps it below a distro's own build.
    FULL_VERSION="${glow_VERSION}-${BUILD_VERSION}~gaofn_${build_arch}"
    echo "  Building $FULL_VERSION"

    docker build . -t "glow-$build_arch" \
        --build-arg glow_VERSION="$glow_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg GLOW_RELEASE="$dir"

    id="$(docker create "glow-$build_arch")"
    docker cp "$id:/glow_$FULL_VERSION.deb" - > "./glow_$FULL_VERSION.deb"
    docker rm "$id" > /dev/null
    # docker cp streams a tar; unpacking it leaves the real .deb in place (trap 5)
    tar -xf "./glow_$FULL_VERSION.deb"

    rm -rf "$dir"
    echo "✅ Successfully built for $build_arch"
}

if [ "$ARCH" = "all" ]; then
    # Upstream publishes x86_64, arm64, i386 and arm (32-bit) Linux builds.
    for build_arch in amd64 arm64 i386 armhf; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="
        build_architecture "$build_arch"
        echo ""
    done
    echo "🎉 All architectures built successfully!"
    ls -la glow_*.deb
else
    build_architecture "$ARCH"
fi
