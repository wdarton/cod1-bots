// node testenv/jams.js <instance...> : how long pairs of bots stood in each other's way, from the log of a match
const fs=require('fs');let all=[];for(const i of process.argv.slice(2)){let g;try{g=fs.readFileSync(`testenv/${i}/codbots/games_mp.log`,'latin1')}catch{continue}
 const P={};for(const m of g.matchAll(/^\s*(\d+):(\d+) NAV;stuck;(\d+);[^;]*;player (\d+) /gm)){const t=+m[1]*60+ +m[2],k=[m[3],m[4]].sort().join('-');const l=P[k]??=[];const c=l[l.length-1];if(c&&t-c[1]<=3)c[1]=t;else l.push([t,t])}
 for(const k in P)for(const[a,b]of P[k])if(b-a>=5)all.push([b-a,i,(/mapname.(mp_\w+)/.exec(g)||[])[1],k,a])}
all.sort((a,b)=>b[0]-a[0]);console.log(`${all.length} jams of 5 seconds or more, longest: `+all.slice(0,8).map(x=>`${x[0]} s ${x[2]} (${x[1]}, bots ${x[3]}, at ${Math.floor(x[4]/60)}:${String(x[4]%60).padStart(2,'0')})`).join('; '));
