#!/usr/bin/env bash
# testenv/round.sh <map>... : the whole route round, one part after the other: walk, ladders, open routes and cover, blocked ways
cd "$(dirname "$0")/.."; date +%T; node tools/walktest.js 45 10 "$@" > testenv/navgen/walk1.txt 2>&1; cut -c1-240 testenv/navgen/walk1.txt | sed 's/, largest.*deaths/ deaths/' | grep -v "^$" | cut -c1-170; date +%T
L=$(for m in "$@"; do grep -lq "l([0-9]*,[0-9]*,(" mod/maps/MP/gametypes/_codbots_nav_$m.gsc && echo $m; done); node tools/laddertest.js $L | grep -v AROUND; date +%T
JOBS=7 ONLY=open node tools/m2test.js "$@" > testenv/navgen/m2open.txt 2>&1; grep "==\|FAIL" testenv/navgen/m2open.txt | cut -c1-300; date +%T
JOBS=11 ONLY=blocked FIRST=70 node tools/m2test.js "$@" > testenv/navgen/m2blocked.txt 2>&1; grep "==" testenv/navgen/m2blocked.txt | grep -c "1 passed, 0 failed, script errors 0"; grep "FAIL\|TIMEOUT\|error" testenv/navgen/m2blocked.txt | grep -v "errors 0" | cut -c1-300; date +%T
