#!/usr/bin/env bash
# testenv/windows.sh [part...] : every check that opens a game window, one after the other, because only one can be open. About 14 minutes for all. Results in testenv/win_*.txt
# Parts: perf package join guest host shots modes. perf (hosting performance) wants the computer to itself. RELDIR= the folder with the package to test, release/ if not set.
cd "$(dirname "$0")/.."
c(){ OUT=client_$1 MODES=$1 MAPS=$2 COUNTS="$3" FIRST=25 node tools/perftest.js client 25; }
for part in ${@:-perf package join guest host shots modes}; do date "+%T $part"; case $part in
perf) (c tdm mp_carentan "1 8 16"; c dm mp_powcamp 16; c hq mp_rocket 16; c sd mp_railyard 16; c re mp_tigertown 16; c bel mp_bocage 16) > testenv/win_perf.txt 2>&1 ;;
package) OUT=${RELDIR:-$PWD/release} node tools/packagetest.js window > testenv/win_package.txt 2>&1 ;;
join) (node tools/plainguest.js; COUNT=1 BOTS=16 DOWNLOAD=1 node tools/plainguest.js lan) > testenv/win_join.txt 2>&1 ;;
guest) node tools/m5client.js guest > testenv/win_guest.txt 2>&1 ;;
host) node tools/m5client.js host > testenv/win_host.txt 2>&1 ;;
shots) node tools/compare.js > testenv/win_compare.txt 2>&1 ;;
modes) for m in bel re sd tdm hq; do HOST=axis INST=22 node tools/hosttest.js $m 2; done > testenv/win_modes.txt 2>&1 ;;
esac; done; date "+%T done"
