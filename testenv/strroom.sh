#!/usr/bin/env bash
# testenv/strroom.sh <instance> <map> <mode> <round> : how much room is left in the engine's table of script strings with 16 bots, after that many rounds
cd "$(dirname "$0")/.."; export INST=$1 MOD=mod,tests/strings LOGFILE=1; node tools/server.js start +set g_gametype $3 +set test_round $4 +set scr_sd_roundlength 0.4 +set scr_sd_scorelimit 0 +set sv_maxclients 18 +set scr_awe_mortar 0 +map $2 > /dev/null
r=$(node tools/server.js wait "SS;END|ShutdownGame:[^S]*$" $((60+$4*32))); sleep 1; node tools/server.js stop >/dev/null; echo "$2 $3 after round $4: room for $(grep -a 'SS;[0-9]' testenv/$1/codbots/games_mp.log | tail -1 | sed 's/.*SS;//') more ($r) $(grep -a 'SS;round' testenv/$1/codbots/games_mp.log | tail -1)"
