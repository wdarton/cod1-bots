#!/usr/bin/env bash
cd "$(dirname "$0")/.."; ALL="mp_hurtgen mp_rocket mp_tigertown mp_chateau mp_dawnville mp_depot mp_ship mp_railyard mp_neuville mp_bocage mp_powcamp mp_stalingrad mp_harbor"
gen(){ echo $ALL | tr ' ' '\n' | xargs -P 6 -I{} sh -c 'node --max-old-space-size=6000 tools/nav/build.js {} > testenv/navgen/{}.txt 2>&1'; rm -rf testenv/mod$1; cp -r mod testenv/mod$1; }
NONUDGE=1 gen A; TIGHT=1 gen C; gen B
sum(){ grep "^==" $1 | awk -v n=$2 '{for(i=1;i<=NF;i++){if($i=="arrived")a+=$(i+1);if($i=="failed")f+=$(i+1);if($i=="snags")s+=$(i+1);if($i=="slips")l+=$(i+1);if($i=="(wall")w+=$(i+1);if($i=="distance")d+=$(i+1)}}END{print n,"arrived",a,"failed",f,"snags",s,"wall",w,"slips",l,"distance",d}'; }
for r in 1 2; do for v in A B C; do BASE=testenv/mod$v JOBS=13 node tools/walktest.js 60 10 $ALL > testenv/keep/walk_$v$r.txt 2>&1; sum testenv/keep/walk_$v$r.txt $v$r; done; done
