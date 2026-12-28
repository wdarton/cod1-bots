#!/usr/bin/env bash
# testenv/final.sh : everything on the finished code, one part after the other. Results in testenv/fin_*.txt
cd "$(dirname "$0")/.."; export LOGFILE=1; rm -f testenv/fin_*.txt; ALL="mp_bocage mp_brecourt mp_carentan mp_chateau mp_dawnville mp_depot mp_harbor mp_hurtgen mp_neuville mp_pavlov mp_powcamp mp_railyard mp_rocket mp_ship mp_stalingrad mp_tigertown"; NEW=$(echo $ALL | sed 's/mp_brecourt mp_carentan //; s/mp_pavlov //')
bash testenv/oldmaps.sh > testenv/fin_1old.txt 2>&1
bash testenv/round.sh $NEW > testenv/fin_2round.txt 2>&1
FIRST=600 node tools/matchtest.js 1.2 5 $ALL > testenv/fin_3tdmdm.txt 2>&1
node tools/hqtest.js > testenv/fin_4tour.txt 2>&1
FIRST=600 MODES=hq LIMIT=300 node tools/matchtest.js 6 5 $ALL > testenv/fin_5hq.txt 2>&1
(UPDATES=20 FIRST=600 MODES=hq LIMIT=300 node tools/matchtest.js 5 5 mp_carentan mp_ship mp_stalingrad mp_tigertown > testenv/fin_6hq20.txt 2>&1) & (sleep 4; FIRST=640 MODES=hq LIMIT=300 node tools/matchtest.js 8 6 mp_hurtgen mp_bocage > testenv/fin_7hq12.txt 2>&1) & wait
echo done > testenv/fin_8done.txt
