#!/usr/bin/env bash
# testenv/pavflee.sh <first instance> : is a bot caught by the explosion on Pavlov more often with this version than with the one in main? 22 rounds each
cd "$(dirname "$0")/.."; export LOGFILE=1; P=$(printf 'p1 %.0s' $(seq 22)); P=${P% }
[ -d testenv/mod_main ] || { mkdir testenv/mod_main; git archive main mod | tar -x -C testenv/mod_main; }
FIRST=$1 JOBS=11 CASES="$P" node tools/sdtest.js mp_pavlov > testenv/pav_new_$1.txt 2>&1 & MODDIR=testenv/mod_main/mod FIRST=$(($1+30)) JOBS=11 CASES="$P" node tools/sdtest.js mp_pavlov > testenv/pav_main_$1.txt 2>&1 & wait
for f in new main; do echo "$f: $(tail -1 testenv/pav_${f}_$1.txt)"; grep ^FAIL testenv/pav_${f}_$1.txt | cut -c1-120; done
