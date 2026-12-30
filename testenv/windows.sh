#!/usr/bin/env bash
# testenv/windows.sh : every check that opens a game window, one after the other, because only one can be open. About 12 minutes. Results in testenv/win_*.txt
# Hosting performance comes first and alone, nothing else should run then. RELDIR= the folder with the package to test, release/ if not set.
cd "$(dirname "$0")/.."; date "+%T performance"
c(){ OUT=client_$1 MODES=$1 MAPS=$2 COUNTS="$3" FIRST=25 node tools/perftest.js client 25; }
(c tdm mp_carentan "1 8 16"; c dm mp_powcamp 16; c hq mp_rocket 16; c sd mp_railyard 16; c re mp_tigertown 16; c bel mp_bocage 16) > testenv/win_perf.txt 2>&1
date "+%T package"; OUT=${RELDIR:-$PWD/release} node tools/packagetest.js window > testenv/win_package.txt 2>&1
date "+%T guest"; node tools/m5client.js guest > testenv/win_guest.txt 2>&1
date "+%T host"; node tools/m5client.js host > testenv/win_host.txt 2>&1
date "+%T shots"; node tools/compare.js > testenv/win_compare.txt 2>&1
date "+%T modes"; for m in bel re sd tdm hq; do HOST=axis INST=22 node tools/hosttest.js $m 2; done > testenv/win_modes.txt 2>&1; date "+%T done"
