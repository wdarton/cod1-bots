#!/usr/bin/env bash
# testenv/sdquick.sh <instance> <map> <per side> <seconds> [more settings] : one short Search and Destroy match, with script errors shown
cd "$(dirname "$0")/.."; export INST=$1 MOD=${MOD:-mod,tests/skirmish} CFG=testenv/awe_user.cfg LOGFILE=2; map=$2; n=$3; s=$4; shift 4
node tools/server.js start +set g_gametype sd +exec test_user.cfg +set codbots_navlog 1 +set developer 1 +set test_axis $n +set test_allies $n "$@" +map $map > /dev/null; node tools/server.js wait "ERROR:|script compile" $s; node tools/server.js stop
grep -a -A9 "script runtime error \*\|script compile" testenv/$INST/codbots/console_mp.log | grep -v "cvar set" | head -${ERR:-24}
grep -aE " (SD|A|W);|;sd;|stuck;|wedged|ExitLevel|perch" testenv/$INST/codbots/games_mp.log | cut -c1-190 | head -${TOP:-70}
