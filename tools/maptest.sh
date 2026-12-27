#!/usr/bin/env bash
# After a map change and after a restart there must be exactly one Otto, back by himself.
export OWNER=$(cat /proc/$$/winpid); cd "$(dirname "$0")/.."; export INST=${1:-5} MOD=mod; S="node tools/server.js"; st(){ echo "-- $1"; $S rcon status | sed -n '4,6p' | grep . || echo "(no clients)"; }
$S start +set g_gametype tdm +set codbots_profile1 "Otto role=rifleman team=axis" +set codbots_add 1 +map mp_carentan >/dev/null; $S wait 'J;0;0;Otto' 20; st "Carentan"
$S rcon map mp_brecourt >/dev/null; sleep 12; st "12 s after map change"
$S rcon map_restart >/dev/null; sleep 7; st "7 s after map_restart"
$S games | grep -E '[JQ];|CODBOTS|InitGame' | cut -c1-90; $S log 400 | grep -iE -A6 'script.*error|^ERROR'; $S stop
