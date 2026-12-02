#!/bin/sh
# Compiles ONE file with exactly the census's include path and shows the whole
# error. Equivalent to whichfailed.sh in the Kindle port.
set -u
cd "$(dirname "$0")/../.." || exit 1
[ $# -ge 1 ] || { echo "usage: build/android/one.sh <file.cpp> [extra flags]"; exit 1; }
F=$1; shift
# Homebrew's android-ndk was the only one here until it was not: that formula
# is gone from this machine and the NDK that survives is the one inside the
# Android SDK, where Gradle gets it. Both are tried, newest SDK copy first,
# and ANDROID_NDK_HOME still wins over either.
if [ -n "${ANDROID_NDK_HOME:-}" ]; then
  NDK="$ANDROID_NDK_HOME"
elif [ -d /opt/homebrew/share/android-ndk ]; then
  NDK=/opt/homebrew/share/android-ndk
else
  NDK=$(ls -d "$HOME"/Library/Android/sdk/ndk/* 2>/dev/null | sort -V | tail -1)
fi
API=${ANDROID_API:-28}
CC="$NDK/toolchains/llvm/prebuilt/darwin-x86_64/bin/aarch64-linux-android$API-clang++"
INC="-Ithird_party -Ilib/hal/posix/arduino-shim -Ilib/hal/posix -Ilib/hal/android -Ilib/hal"
for d in $(find freeink-sdk/libs -type d -name include); do INC="$INC -I$d"; done
for d in lib/*/; do INC="$INC -I${d%/}"; done
INC="$INC -Ilib/uzlib/src -Ilib/miniz/src -Isrc -Ilib -Isrc/components -Isrc/activities -Isrc/util -Isrc/network"
INC="$INC -Ifreeink-sdk/libs/book/FreeInkBook/third_party/libunibreak"
INC="$INC -Ifreeink-sdk/libs/book/FreeInkBook/third_party/tjpgd"
VER=${CROSSPOINT_VERSION:-android-dev}
DEF="-D${FREEINK_DEVICE:-FREEINK_DEVICE_HIBREAK}=1 -DANDROID=1"
DEF="$DEF -DCROSSPOINT_VERSION=\"$VER\" -DARDUINOJSON_ENABLE_ARDUINO_STRING=1"
exec "$CC" -std=c++20 -fsyntax-only $INC $DEF "$@" "$F"
