#!/usr/bin/env bash
# everything for the first three maps, one suite after another
cd "$(dirname "$0")/.."; export LOGFILE=1; sum(){ echo "$1: $(grep -c '  PASS' $2) pass, $(grep -c '  FAIL' $2) fail"; grep -E 'FAIL|EXITED|TIMEOUT|\*\*|_codbots[a-z_]*\.gsc' $2 | cut -c1-260; }
date +%T; FIRST=60 node tools/m3test.js > testenv/r3_1.txt; sum "milestone 3" testenv/r3_1.txt; date +%T
node tools/m4test.js > testenv/r4_1.txt; sum "milestone 4" testenv/r4_1.txt; date +%T
(FIRST=140 node tools/m2test.js > testenv/r2_1.txt; sum "milestone 2" testenv/r2_1.txt) & (node tools/m5test.js > testenv/r5_1.txt; sum "milestone 5" testenv/r5_1.txt) & wait; date +%T
bash tools/m1test.sh 3 +set scr_awe_mortar 0 > testenv/r1.txt 2>&1 </dev/null; echo "milestone 1: $(grep -c 'T;PASS' testenv/r1.txt) pass, $(grep -c 'T;FAIL' testenv/r1.txt) fail"; bash tools/maptest.sh 5 > testenv/r5.txt 2>&1 </dev/null; echo "map change: rejoined $(grep -c joined testenv/r5.txt) of 3"; date +%T
