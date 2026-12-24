#!/bin/sh
set -e
cd "$(dirname "$0")/.."

nfd=nativefiledialog-extended/src

build() {
    target=$1
    compiler=$2
    source=$3
    shift 3
    mkdir -p "build/$target" "libs/$target"
    $compiler -O2 -DNDEBUG -fPIC -fno-exceptions -I "$nfd/include" "$@" -c "$nfd/$source" -o "build/$target/nfd.o"
    rm -f "libs/$target/libnfd.a"
    ar rcs "libs/$target/libnfd.a" "build/$target/nfd.o"
}

case "$(uname -s)" in
    Linux)
        case "$(uname -m)" in
            x86_64) target=linux-x64 ;;
            aarch64) target=linux-aarch64 ;;
            *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
        esac
        build "$target" "${CXX:-c++}" nfd_portal.cpp -std=c++20 -fno-rtti -DNFD_PORTAL -DNFD_X11 $(pkg-config --cflags dbus-1)
        ;;
    Darwin)
        for arch in x64:x86_64 aarch64:arm64; do
            build "macos-${arch%%:*}" "${CC:-cc}" nfd_cocoa.m -arch "${arch##*:}" -mmacosx-version-min=11.0 -DNFD_MACOS_ALLOWEDCONTENTTYPES=1
        done
        ;;
    *)
        echo "Unsupported system: $(uname -s)" >&2
        exit 1
        ;;
esac
