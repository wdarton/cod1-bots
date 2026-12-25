#!/usr/bin/env bash
# Compiles the DLL to native/build/ only. It never replaces mod/game_mp_x86.dll by itself:
# Smart App Control judges each new build separately, and the one in mod/ is known to load.
cd "$(dirname "$0")/.."; mkdir -p native/build
ZIG=${ZIG:-$PWD/.tools/zig-windows-x86_64-0.13.0/zig.exe}
export ZIG_GLOBAL_CACHE_DIR="$PWD/testenv/zig-cache" ZIG_LOCAL_CACHE_DIR="$PWD/testenv/zig-cache"
"$ZIG" cc -target x86-windows-gnu -shared -O2 -s -Wall -Wextra -o native/build/game_mp_x86.dll native/codbots_game.c && sha256sum native/build/game_mp_x86.dll mod/game_mp_x86.dll
