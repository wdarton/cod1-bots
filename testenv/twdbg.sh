#!/usr/bin/env bash
# testenv/twdbg.sh minutes : teamwork 100 against 0, both ways round, and in which situations fights are won
cd "$(dirname "$0")/.."; rm -rf testenv/mod_twD; cp -r mod testenv/mod_twD; node testenv/twdbg.js patch; export MODDIR=testenv/mod_twD
bash testenv/twab.sh 600 100 0 $1; cat testenv/6[01][0-9]/codbots/games_mp.log | grep "DBK;" > testenv/dbk.txt; bash testenv/twab.sh 600 0 100 $1; cat testenv/6[01][0-9]/codbots/games_mp.log | grep "DBK;" >> testenv/dbk.txt; node testenv/twdbg.js
