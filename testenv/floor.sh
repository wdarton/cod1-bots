#!/usr/bin/env bash
# testenv/floor.sh <inst> <map> "x0 x1 step" "y0 y1 step" z depth
cd "$(dirname "$0")/.."; export INST=$1 MOD=mod,tests/watch,tests/floor; node tools/server.js start +set g_gametype tdm +set scr_awe_mortar 0 +set fl_x "$3" +set fl_y "$4" +set fl_z $5 +set fl_d $6 +map $2 >/dev/null; node tools/server.js wait 'FL;END|ERROR:|script .*error' 100; node tools/server.js stop >/dev/null; grep "FL;\|FB;" testenv/$1/codbots/games_mp.log | cut -c8-300; grep -A5 "script .*error" testenv/$1/codbots/console_mp.log | head
