#!/usr/bin/env bash
# Milestone 1 acceptance run on an isolated loopback dedicated server. Usage: tools/m1test.sh [instance] [extra +set args]
export OWNER=$(cat /proc/$$/winpid); cd "$(dirname "$0")/.."; export INST=${1:-3}; shift; export MOD=${MOD:-mod,tests/watch,tests/m1}
P=$(node tools/server.js start +set g_gametype tdm +set codbots_profile1 "Otto role=rifleman team=axis" +set codbots_add 1 "$@" +map mp_carentan)
if node tools/server.js wait 'T;KICKME|T;END|script (compile|runtime) error|ERROR:' 75; then node tools/server.js rcon clientkick 0 | head -2; node tools/server.js wait 'T;END|ERROR:' 20; fi
node tools/server.js games | grep -E 'T;|CODBOTS|[JQDK];' | cut -c1-190; node tools/server.js log 400 | grep -iE -A9 'script.*error|^ERROR' | head -40; node tools/server.js stop
