// node testenv/belsum.js first last : how Behind Enemy Lines went, from the logs of these instances
const fs=require('fs');const [a,b]=process.argv.slice(2).map(Number),med=l=>l.length?l.slice().sort((x,y)=>x-y)[l.length>>1]:'-',avg=l=>l.length?(l.reduce((x,y)=>x+y,0)/l.length).toFixed(1):'-';
const tot={};const add=(k,v)=>(tot[k]=tot[k]||[]).push(...[].concat(v));
for(let n=a;n<=(b||a);n++){let g;try{g=fs.readFileSync(`testenv/${n}/codbots/games_mp.log`,'latin1')}catch{continue}
 const map=(/mapname\\(\w+)/.exec(g)||[])[1],L=g.split('\n').map(l=>/^\s*(\d+):(\d+) (.*)/.exec(l)).filter(Boolean).map(m=>[+m[1]*60+ +m[2],m[3].trim()]);
 const born={},lives=[],c={},n1=k=>c[k]=(c[k]||0)+1,flee={};let end=0;
 for(const[t,l]of L){let m;end=t;
  if(m=/^BEL;caught;\d+;([^;]*);(\w+)/.exec(l))n1('caught '+m[1]+' '+m[2]);if(m=/^BEL;(hidden|hide|flee|away|unstuck|hunt)/.exec(l)){n1(m[1]);if(m[1]==='hunt')n1(l.split(';').pop())}
  if(m=/^BEL;flee;(\d+)/.exec(l))flee[m[1]]=t;if(m=/^BEL;away;(\d+)/.exec(l))delete flee[m[1]];
  if(m=/^BEL;side;(\d+);\w+;allies/.exec(l))born[m[1]]=t+2;
  if(m=/^K;[^;]*;(\d+);allies;/.exec(l)){if(born[m[1]]!==undefined){lives.push(Math.max(0,t-born[m[1]]))}delete born[m[1]];if(flee[m[1]]!==undefined){n1('killed in flight');delete flee[m[1]]}}
  if(/;axis;[^;]*;[^;]*;\d+;allies;/.test(l)&&/^K;/.test(l))n1('hunters killed');}
 const still=Object.values(born).map(t=>end-t);
 console.log(`${n} ${map}: hunted lives ${lives.length} (+${still.length} at the end), median ${med(lives)} s, mean ${avg(lives)}, longest ${Math.max(0,...lives,...still)}; ${Object.entries(c).map(([k,v])=>k+' '+v).join(', ')}`);
 add('lives',lives);for(const k in c)add(k,c[k])}
console.log('all: lives',tot.lives.length,'median',med(tot.lives),'mean',avg(tot.lives),Object.entries(tot).filter(([k])=>k!=='lives').map(([k,v])=>k+' '+v.reduce((x,y)=>x+y,0)).join(', '));
