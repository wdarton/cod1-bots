#!/usr/bin/env bash
# testenv/film.sh <name> <seed> [mod folders] : film the straight runs in 10 ms steps and print drawn against real speed
cd "$(dirname "$0")/.."; BASE=${3:-mod} MODE=legs FPS=100 node tools/runby.js mp_brecourt $2 $1 2>&1 | grep -E "RB;|pictures|none"; node testenv/upper.js testenv/runby_$1 testenv/runby_$1.log testenv/film_$1.png; rm -rf testenv/runby_$1
