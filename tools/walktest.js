// node tools/walktest.js [seconds] [bots] [map...] : runs the soak test on several maps at once and summarises it
// The logs are what limits how many servers can run side by side: with DEV=1 the game writes a line for every command of every bot, and with more than four servers it falls behind and bots get stuck
const {spawn}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..');const [sec='40',bots='10',...m]=process.argv.slice(2),maps=m.length?m:['mp_carentan','mp_brecourt','mp_pavlov'];
const run=(args,env)=>new Promise(r=>{let o='';const p=spawn(process.execPath,[path.join(__dirname,'server.js'),...args],{env:{...process.env,...env}});p.stdout.on('data',d=>o+=d);p.on('close',()=>r(o.trim()))});
require('./pool.js').pool(maps,async(map,i)=>{const inst=String(40+i),home=path.join(root,'testenv',inst),env={INST:inst,MOD:'mod,tests/walk'};
  await run(['start','+set','g_gametype','tdm','+set','scr_awe_mortar','0','+set','developer',process.env.DEV||'0','+set','test_bots',bots,'+set','test_seconds',sec,'+map',map],env);
  const r=await run(['wait','WK;end|script (compile|runtime) error|ERROR:',String(+sec+30)],env);await run(['stop'],env);
  const rd=f=>{try{return fs.readFileSync(path.join(home,'codbots',f),'latin1')}catch{return ''}},g=rd('games_mp.log'),L=g.split('\n');
  const arr=L.filter(l=>/WK;arrived/.test(l)),fail=L.filter(l=>/WK;failed/.test(l)),stuck=L.filter(l=>/NAV;stuck/.test(l)),plan=[...g.matchAll(/;plan (\d+)/g)].map(x=>+x[1]).sort((a,b)=>a-b);
  const by={};for(const l of stuck){const[, ,n,e,w,k,o]=l.split(';');const key=e+' '+w;(by[key]??={n:0,o}).n++}
  const walked=[...g.matchAll(/WK;bot;\d+;([\d.]+)/g)].map(x=>+x[1]);
  return `== ${map} (${r})  arrived ${arr.length}, failed ${fail.length}, snags ${stuck.length} (wall ${stuck.filter(l=>/;wall;/.test(l)).length}, player ${stuck.filter(l=>/;player/.test(l)).length}), slips ${(g.match(/NAV;slip/g)||[]).length}, distance ${Math.round(walked.reduce((a,b)=>a+b,0))}, plan ms median ${plan[plan.length>>1]} max ${plan[plan.length-1]}, largest 0.1s step ${Math.max(...[...g.matchAll(/maxstep ([\d.]+)/g)].map(x=>+x[1]))}, deaths ${[...g.matchAll(/deaths (\d+)/g)].reduce((a,x)=>a+ +x[1],0)}\n`
   +Object.entries(by).filter(([k])=>/wall/.test(k)).sort((a,b)=>b[1].n-a[1].n).slice(0,12).map(([k,v])=>`   ${v.n}x edge ${k} at ${v.o}`).join('\n')+'\n'+fail.slice(0,5).map(l=>'   '+l.trim()).join('\n')+(rd('console_mp.log').match(/\*+ script [\s\S]*?\*{10,}\r?\n[\s\S]{0,300}/)||[''])[0]
},+process.env.JOBS||7).then(r=>console.log(r.join('\n')));
