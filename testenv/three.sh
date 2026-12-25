#!/usr/bin/env bash
# testenv/three.sh <tag> <map> [mod folder] : three servers, each with other fixed routes, on one map. About 60 seconds.
cd "$(dirname "$0")/.."; export COURSE=1 BASE=${3:-mod}; O=${OFF:-0}
for i in 1 2 3; do (sleep $((i*2-2)); ARGS="+set smooth_seed $((i*331))" TAG=$1$i FIRST=$((O+129+i)) node tools/smoothtest.js 35 8 $2 > testenv/climb/$1$i.txt 2>&1) & done; wait
node -e "
const {read,measure,show,routes}=require('./tools/smoothtest.js'),fs=require('fs');const all=[];let sn=0,sl=0,falls=0,ok=0,no=[],ms=0;const W={};
for(const i of [1,2,3]){const f='testenv/smooth_$1'+i+'_$2.log';for(const x of Object.values(read(f)))all.push(measure(x,false));const g=fs.readFileSync(f,'latin1');sn+=(g.match(/NAV;stuck/g)||[]).length;sl+=(g.match(/NAV;slip/g)||[]).length;falls+=(g.match(/^ *[0-9:]+ [KD];.*FALL/gm)||[]).length;const r=routes(f);for(const k in r)if(r[k]){ok++}else no.push(i+':'+k);for(const l of g.match(/NAV;stuck.*/g)||[]){const p=l.split(';');const k=p[3]+' '+p[4].split(' ')[0]+(p[3]==='start'?' '+p[6].replace(/\.\d+/g,''):'');W[k]=(W[k]||0)+1}}
console.log(show('$1 $2'.slice(0,13),all));console.log('finished',ok,'not',no.length,no.join(' '),'| snags',sn,'slips',sl,'hurt by falls',falls);console.log(Object.entries(W).sort((a,b)=>b[1]-a[1]).slice(0,12).map(x=>x[1]+'x '+x[0]).join(' | '));"
grep -h "script.*error" testenv/climb/$1?.txt
