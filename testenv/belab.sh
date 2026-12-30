#!/usr/bin/env bash
# testenv/belab.sh name moddir runs : Behind Enemy Lines on all 16 maps, one minute each, with another copy of the mod
cd "$(dirname "$0")/.."; ALL="mp_bocage mp_brecourt mp_carentan mp_chateau mp_dawnville mp_depot mp_harbor mp_hurtgen mp_neuville mp_pavlov mp_powcamp mp_railyard mp_rocket mp_ship mp_stalingrad mp_tigertown"
export LOGFILE=1 JOBS=16 MODES=bel MODDIR=$2; for r in $(seq ${3:-1}); do FIRST=600 node tools/matchtest.js 1 ${SIDE:-5} $ALL > testenv/belab_$1_$r.txt 2>&1; echo "$1 run $r: $(node testenv/belrisk.js 600 615 | tr '\n' ' ')"; done
