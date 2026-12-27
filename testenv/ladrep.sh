#!/usr/bin/env bash
# testenv/ladrep.sh <inst> <map> <a>b> : trace one ladder in the whole ladder test
cd "$(dirname "$0")/.."; export INST=$1 MOD=${BASE:-mod},tests/watch,tests/ladder; node tools/server.js start +set g_gametype tdm +set scr_awe_mortar 0 +set ld_trace "$3" +map $2 >/dev/null; node tools/server.js wait 'LD;END|ERROR:|script compile error' 100 >/dev/null; node tools/server.js stop >/dev/null; f=testenv/$1/codbots/games_mp.log; echo "$1 $(grep -c 'LD;PASS' $f) pass; $(grep 'LD;FAIL' $f | cut -c8-150 | tr '\n' '|') traced: $(grep "LD;.*$3" $f | cut -c8-120)"
