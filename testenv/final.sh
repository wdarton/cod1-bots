#!/usr/bin/env bash
# testenv/final.sh [part...] : everything on the finished code. Results in testenv/fin_*.txt. Parts: team bel re sd old round tdm tour hq (all of them, one after the other, if none is named). host opens game windows, so it only runs when named, or: bash testenv/final.sh host
# Each part keeps up to about twelve servers busy, which is what the computer can take, so parts do not run side by side.
cd "$(dirname "$0")/.."; export LOGFILE=1; ALL="mp_bocage mp_brecourt mp_carentan mp_chateau mp_dawnville mp_depot mp_harbor mp_hurtgen mp_neuville mp_pavlov mp_powcamp mp_railyard mp_rocket mp_ship mp_stalingrad mp_tigertown"; NEW=$(echo $ALL | sed 's/mp_brecourt mp_carentan //; s/mp_pavlov //'); SD=$(echo $ALL | sed 's/mp_chateau //; s/mp_ship //')
node tools/checkcomments.js || exit 1 # code behind a comment never runs
for part in ${@:-team bel re sd old round tdm tour hq}; do date "+%T $part"; case $part in
re) FIRST=800 JOBS=${JOBS:-16} CASES="p r f c n" node tools/retest.js > testenv/fin_retour.txt 2>&1
 (FIRST=890 CASES="g" node tools/retest.js mp_carentan mp_harbor mp_stalingrad > testenv/fin_reperson.txt 2>&1) & (sleep 5; MODE=re FIRST=480 node tools/roundtest.js > testenv/fin_rerounds.txt 2>&1) & wait
 FIRST=700 JOBS=${JOBS:-16} MODES=re node tools/matchtest.js 6 5 $ALL > testenv/fin_rematch.txt 2>&1; node testenv/resum.js 700 715 x > testenv/fin_resum.txt ;;
team) JOBS=${JOBS:-16} CASES="c p v w" FIRST=1500 node tools/teamtest.js > testenv/fin_team.txt 2>&1
 JOBS=${JOBS:-12} CASES="msd mre mhq mbel" FIRST=1500 node tools/teamtest.js mp_carentan mp_dawnville mp_stalingrad > testenv/fin_teammodes.txt 2>&1 ;;
bel) JOBS=${JOBS:-16} CASES="h e r" FIRST=900 node tools/beltest.js > testenv/fin_beltour.txt 2>&1
 (CASES="n a s b" FIRST=950 JOBS=12 node tools/beltest.js mp_carentan mp_brecourt mp_stalingrad > testenv/fin_belcases.txt 2>&1) & (sleep 5; node tools/belhost.js > testenv/fin_belhost.txt 2>&1) & wait
 FIRST=600 JOBS=${JOBS:-16} MODES=bel node tools/matchtest.js 5 5 $ALL > testenv/fin_belmatch.txt 2>&1 ;;
sd) node tools/sdtest.js > testenv/fin_sdtour.txt 2>&1
 (CASES="x0 x1 y0,y1 z0 h0 h1 g0,g1 m0 m1" FIRST=460 node tools/sdtest.js mp_carentan > testenv/fin_sdcases.txt 2>&1) & (sleep 8; FIRST=480 node tools/roundtest.js > testenv/fin_sdrounds.txt 2>&1) & wait
 FIRST=700 MODES=sd node tools/matchtest.js 6 5 $SD > testenv/fin_sdmatch.txt 2>&1
 (UPDATES=20 FIRST=720 MODES=sd node tools/matchtest.js 5 5 mp_carentan mp_pavlov mp_stalingrad mp_tigertown > testenv/fin_sd20.txt 2>&1) & (sleep 4; FIRST=740 MODES=sd node tools/matchtest.js 8 6 mp_hurtgen mp_bocage > testenv/fin_sd12.txt 2>&1) & wait ;;
old) bash testenv/oldmaps.sh > testenv/fin_1old.txt 2>&1 ;;
round) bash testenv/round.sh $NEW > testenv/fin_2round.txt 2>&1 ;;
tdm) FIRST=600 node tools/matchtest.js 1.2 5 $ALL > testenv/fin_3tdmdm.txt 2>&1 ;;
tour) FIRST=550 node tools/hqtest.js > testenv/fin_4tour.txt 2>&1 ;;
host) for m in bel re sd tdm hq; do HOST=axis INST=22 node tools/hosttest.js $m 2; done > testenv/fin_host.txt 2>&1 ;;
hq) FIRST=600 MODES=hq LIMIT=300 node tools/matchtest.js 6 5 $ALL > testenv/fin_5hq.txt 2>&1 ;;
esac; done; date "+%T done"
