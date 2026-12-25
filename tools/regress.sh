#!/usr/bin/env bash
# Everything, headless, one after another. Usage: tools/regress.sh [rounds of the random parts]
cd "$(dirname "$0")/.."; R=${1:-2}; sum(){ echo "$1: $(grep -c '  PASS' $2) pass, $(grep -c '  FAIL' $2) fail"; grep -E 'FAIL|EXITED|TIMEOUT|\*\*|_codbots[a-z_]*\.gsc' $2 | cut -c1-260; }
for n in $(seq $R); do node tools/m5test.js > testenv/r5_$n.txt; sum "milestone 5, run $n" testenv/r5_$n.txt; done
for n in $(seq $R); do node tools/m4test.js > testenv/r4_$n.txt; sum "milestone 4, run $n" testenv/r4_$n.txt; grep -E '^(greenhorn|regular|hardened|veteran)' testenv/r4_$n.txt; done
for n in $(seq $R); do node tools/m3test.js > testenv/r3_$n.txt; sum "milestone 3, run $n" testenv/r3_$n.txt; done
for n in $(seq $R); do node tools/m2test.js > testenv/r2_$n.txt; sum "milestone 2, run $n" testenv/r2_$n.txt; done
bash tools/m1test.sh 3 +set scr_awe_mortar 0 > testenv/r1.txt 2>&1 </dev/null; echo "milestone 1: $(grep -c 'T;PASS' testenv/r1.txt) pass, $(grep -c 'T;FAIL' testenv/r1.txt) fail"
bash tools/maptest.sh 5 > testenv/r5.txt 2>&1 </dev/null; echo "map change: rejoined $(grep -c joined testenv/r5.txt) of 3"
node tools/walktest.js 60 10 | grep '=='
for n in $(seq $R); do node tools/matchtest.js 1.5 6 | cut -c1-420; done; echo REGRESSION DONE
