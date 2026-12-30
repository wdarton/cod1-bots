// node testenv/belrisk.js first last : how dangerous it is to hide and to move for the hunted: deaths per minute in each, and kills made in each
const fs=require('fs');const[a,b]=process.argv.slice(2).map(Number);const T={hiding:0,moving:0},D={hiding:0,moving:0},K={hiding:0,moving:0};let first=[0,0],lives=0;
for(let n=a;n<=b;n++){let g;try{g=fs.readFileSync(`testenv/${n}/codbots/games_mp.log`,'latin1')}catch{continue}const st={};let end=0;
 const go=(s,k,t)=>{const p=st[s];if(p)T[p.k]+=t-p.t;st[s]=k?{k,t}:undefined};
 for(const l of g.split('\n')){const m=/^\s*(\d+):(\d+) (.*)/.exec(l);if(!m)continue;const t=+m[1]*60+ +m[2],x=m[3].trim();let q;end=t;
  if(q=/^BEL;side;(\d+);\w+;allies/.exec(x)){go(q[1],undefined,t);st[q[1]]={k:'moving',t:t+2};lives++}else if(q=/^BEL;hide;(\d+)/.exec(x))go(q[1],'moving',t);else if(q=/^BEL;hidden;(\d+)/.exec(x))go(q[1],'hiding',t);else if(/ExitLevel|^W;/.test(x))break;
  else if(q=/^K;[^;]*;(\d+);allies;/.exec(x)){if(st[q[1]]){D[st[q[1]].k]++;go(q[1],undefined,t)}}else if(q=/^K;[^;]*;\d+;axis;[^;]*;\d*;(\d+);allies/.exec(x)){if(st[q[1]])K[st[q[1]].k]++}}
 for(const s in st)go(s,undefined,end)}
const d=D.hiding+D.moving,t=T.hiding+T.moving;console.log(`mean life ${(t/d).toFixed(1)} s (${d} deaths in ${t} s, +-${(t/d/Math.sqrt(d)).toFixed(1)}), kills per life ${((K.hiding+K.moving)/d).toFixed(2)}`);
for(const k in T)console.log(`  ${k}: ${T[k]} s, ${(D[k]/T[k]*60).toFixed(2)} deaths and ${(K[k]/T[k]*60).toFixed(2)} kills a minute`);
