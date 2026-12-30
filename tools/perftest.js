// node tools/perftest.js [server|all|changes|client] [seconds] : what bots cost.
//   server:  a dedicated server with 0, 1, 8 and 16 players on three maps in two modes, one at a time, then the map changes
//   all:     the same for every mode on every map that offers it, five servers at a time (JOBS=). About 80 minutes
//   changes: only map changes with 16 bots on one server
//   client:  a person hosting a match in a window (this is the harder case: game and bots share one processor core). The person is in the match
//   restart: the pause when the scripts are read again, as at every new round: without the mod, with it, and with 16 bots
//   long:    servers that go from match to match with 16 bots, 32 maps and modes each. Six at a time, about 12 minutes
// MODES="tdm hq" MAPS="mp_ship mp_depot" COUNTS="0 16" narrow it down, UPDATES=20 runs at the game's own rate, MOD= (empty) without the mod,
// OUT=name is the result file testenv/perf_<name>.json. Nothing else should be running.
// The engine's own com_speeds log gives the time of every pass. A server frame is due every 25 ms at 40 updates a second, every 50 ms at 20.
const {execFile,execFileSync}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..'),what=process.argv[2]||'server',SEC=+process.argv[3]||45,RATE=+process.env.UPDATES||40,DUE=1000/RATE;
const MODNAME=process.env.MOD??'mod',ALL='mp_bocage mp_brecourt mp_carentan mp_chateau mp_dawnville mp_depot mp_harbor mp_hurtgen mp_neuville mp_pavlov mp_powcamp mp_railyard mp_rocket mp_ship mp_stalingrad mp_tigertown'.split(' '),NOSD=['mp_chateau','mp_ship'];
const sleep=ms=>new Promise(r=>setTimeout(r,ms)),q=(a,p)=>a.length?[...a].sort((x,y)=>x-y)[Math.min(a.length-1,Math.floor(a.length*p))]:0,rows=[];
// processor time and memory of a process, without stopping the other measurements for it
const proc=p=>new Promise(done=>execFile('powershell',['-NoProfile','-Command',`$p=Get-Process -Id ${p}; "$($p.TotalProcessorTime.TotalMilliseconds) $($p.WorkingSet64) $($p.PrivateMemorySize64)"`],{encoding:'utf8'},(e,o='')=>{const [c,m,v]=o.trim().split(' ');done({at:Date.now(),cpu:+String(c).replace(',','.'),mem:+m/1048576,own:+v/1048576})}));
function server(inst){const home=path.join(root,'testenv',String(inst)),cfg=path.join(root,'testenv',`perf_${inst}.cfg`),env={...process.env,INST:String(inst),MOD:MODNAME,CFG:cfg,LOGFILE:what==='long'?'1':'2'},rd=f=>{try{return fs.readFileSync(path.join(home,'codbots',f),'latin1')}catch{return ''}};
 const srv=(a,x={})=>new Promise(done=>execFile(process.execPath,[path.join(__dirname,'server.js'),...a],{env:{...env,...x},encoding:'utf8'},(e,o)=>done(String(o||'').trim())));
 const here=()=>rd('games_mp.log').split('InitGame').pop();
 const bots=async(n,secs)=>{for(let i=0;i<secs*2;i++){await sleep(500);if((here().match(/CODBOTS;joined/g)||[]).length>=n)return true}return false};
 // everything that need not be on the command line goes into the settings file: the game reads only about 32 commands from its command line
 const start=async(gt,map,n,x={},e={})=>{const set={sv_maxclients:20,com_speeds:1,[`scr_${gt}_scorelimit`]:0,[`scr_${gt}_timelimit`]:0,[`scr_${gt}_roundlimit`]:0,...(process.env.UPDATES&&!MODNAME?{sv_fps:process.env.UPDATES}:{}),codbots_count:n,...x};
  fs.writeFileSync(cfg,fs.readFileSync(path.join(root,'testenv/awe_user.cfg'),'latin1')+'\n'+Object.entries(set).map(([k,v])=>`set ${k} "${v}"\n`).join(''),'latin1');
  return +(await srv(['start','+set','g_gametype',gt,'+exec','test_user.cfg','+map',map],e)).split('\n').pop()};
 async function measure(label,p,n,x={}){ // from the end of the log so far, for SEC seconds
  const cl=path.join(home,'codbots','console_mp.log'),from=fs.statSync(cl).size, // not by reading it: that holds up the server's own writing
   gf=rd('games_mp.log').length,a=await proc(p);let mem=a.mem,b;for(let i=0;i<SEC/5;i++){await sleep(5000);b=await proc(p);mem=Math.max(mem,b.mem)}const w=b.at-a.at,to=fs.statSync(cl).size,l=rd('console_mp.log').slice(from,to),g=rd('games_mp.log').slice(gf);
  const F=[...l.matchAll(/frame:(\d+) all:\s*(-?\d+) sv:\s*(-?\d+)/g)].map(m=>({all:+m[2],sv:+m[3]}));
  // on a dedicated server the counter runs against the clock: the step between two lines is the time one pass of the server loop took (about 8 ms when idle)
  if(F.length&&F[F.length-1].sv<0){for(let i=F.length-1;i>0;i--){const d=F[i-1].sv-F[i].sv;F[i]={all:d,sv:d}}F.shift()}
  const all=F.map(f=>f.all),sv=F.map(f=>f.sv);
  // each new round of Search and Destroy and Retrieval reads the scripts again. That pause belongs to the game, so it is counted on its own
  const r={label,n,...x,rate:RATE,cpu:100*(b.cpu-a.cpu)/w,mem,own:b.own,frames:F.length,fps:F.length/(w/1000),sv95:q(sv,.95),sv99:q(sv,.99),svMax:Math.max(0,...sv),late:sv.filter(v=>v>DUE).length,over:sv.filter(v=>v>50).length,pauses:sv.filter(v=>v>100),low:q(all,.99),rounds:(g.match(/InitGame/g)||[]).length,kills:(g.match(/ K;/g)||[]).length,stuck:(g.match(/CODBOTS;(stuck|wedged)[^\n]*/g)||[]),errors:(l.match(/script runtime error \*/g)||[]).length};
  rows.push(r);console.log(`${label.padEnd(26)} ${String(n).padStart(2)} players  processor ${r.cpu.toFixed(0).padStart(3)} %  memory ${mem.toFixed(0)} MB  ${what==='client'?'server frame':'server loop'}: 95% under ${r.sv95} ms, longest ${r.svMax} ms, over ${DUE} ms ${r.late}x, over 50 ms ${r.over}x of ${F.length}`+(what==='client'?`  picture ${r.fps.toFixed(0)} per second, slowest 1% ${r.low} ms`:'')+`  kills ${r.kills}, stuck ${r.stuck.length}, errors ${r.errors}`+(r.rounds?`, ${r.rounds} new rounds`:''));save();return r}
 return{srv,bots,start,measure,here,rd,home}}
const LONG=async function(){
 const per=+process.env.CHANGES||32,combos=['tdm','dm','hq','sd','re','bel'].flatMap(g=>ALL.filter(m=>g!=='sd'||!NOSD.includes(m)).map(m=>[g,m])),N=combos.length,mix=Array.from({length:N},(_,i)=>combos[i*35%N]),K=+process.env.JOBS||6;
 await Promise.all(Array.from({length:K},async(_,k)=>{await sleep(k*1500);const s=server((+process.env.FIRST||25)+k),mine=Array.from({length:per},(_,i)=>mix[(k*Math.ceil(N/K)+i)%N]),short=[],own=[];
  const p=await s.start(mine[0][0],mine[0][1],16,{com_speeds:0});await s.srv(['wait','InitGame','25']);
  for(let i=0;i<per;i++){const [g,m]=mine[i];if(i){await s.srv(['rcon','set','sv_mapRotationCurrent',`"gametype ${g} map ${m}"`]);await sleep(600);await s.srv(['rcon','map_rotate']);await sleep(2500)}
   const t=Date.now(),on=await s.bots(16,40),h=s.here();if(!on||!h.includes('mapname\\'+m)||!h.includes('g_gametype\\'+g))short.push(`${g} ${m}: ${(h.match(/CODBOTS;joined/g)||[]).length} bots`);await sleep(Math.max(4000,SEC*1000-(Date.now()-t)));own.push(+(await proc(p)).own.toFixed(1))}
  await s.srv(['rcon','quit']);await s.srv(['stop']);const l=s.rd('console_mp.log'),g=s.rd('games_mp.log'),e=(l.match(/script runtime error[^\n]*\n[^\n]*\n?[^\n]*/g)||[]),x=l.match(/[^\n]*(exceeded|overflow|out of memory|Hunk_Alloc failed)[^\n]*/gi)||[];
  const r={server:k,changes:per-1,own,short,errors:e,limits:x,kills:(g.match(/ K;/g)||[]).length,stuck:(g.match(/CODBOTS;(stuck|wedged)[^\n]*/g)||[])};rows.push(r);save();
  console.log(`server ${k+1}: ${per-1} changes of map and mode in one go, all 16 bots there ${per-short.length} of ${per} times${short.length?' ('+short.join('; ')+')':''}. Memory of its own ${own[0]} MB, in the middle ${own[per>>1]}, at the end ${own[per-1]}, most ${Math.max(...own)}. Kills ${r.kills}, stuck ${r.stuck.length}, script errors ${e.length}${e.length?' ('+[...new Set(e.map(v=>v.replace(/\s+/g,' ').slice(0,140)))].slice(0,3).join(' | ')+')':''}, limits hit ${x.length}${x.length?' ('+[...new Set(x)].slice(0,3).join(' | ')+')':''}`)}))
};
const save=()=>fs.writeFileSync(path.join(root,'testenv',`perf_${process.env.OUT||what}.json`),JSON.stringify(rows));
(async()=>{const list=(v,d)=>v?v.split(' ').filter(Boolean):d,maps=list(process.env.MAPS,what==='all'?ALL:['mp_carentan','mp_brecourt','mp_pavlov']),counts=list(process.env.COUNTS,['0','1','8','16']).map(Number),modes=list(process.env.MODES,what==='all'?['tdm','dm','hq','sd','re','bel']:what==='client'?['tdm']:['tdm','dm']);
 const jobs=modes.flatMap(gt=>maps.filter(m=>gt!=='sd'||!NOSD.includes(m)).flatMap(map=>counts.map(n=>({gt,map,n}))));
 if(what==='server'||what==='all'){const FIRST=+process.env.FIRST||25;const one=async(j,inst)=>{const s=server(inst),p=await s.start(j.gt,j.map,j.n);await s.srv(['wait','InitGame','25']);if(MODNAME&&!await s.bots(j.n,45))console.log(`  ${j.gt} ${j.map}: only ${(s.here().match(/CODBOTS;joined/g)||[]).length} of ${j.n} bots joined`);await sleep(4000);try{await s.measure(j.gt+' '+j.map.slice(3),p,j.n,{gt:j.gt,map:j.map})}catch(e){console.log(`  ${j.gt} ${j.map} ${j.n}: ${e.message}`)}await s.srv(['stop']);await sleep(800)};
  let next=0;await Promise.all(Array.from({length:Math.min(jobs.length,what==='all'?+process.env.JOBS||5:1)},async(_,k)=>{await sleep(k*2500);while(next<jobs.length)await one(jobs[next++],FIRST+k)}))}
 if(what==='server'||what==='changes'){const s=server(+process.env.FIRST||25),p=await s.start('tdm','mp_carentan',16);await s.srv(['wait','InitGame','25']);await s.bots(16,30);await sleep(3000);await s.measure('same server, carentan',p,16);
  for(const m of ['mp_brecourt','mp_pavlov','mp_carentan']){await s.srv(['rcon','map',m]);await sleep(3000);await s.bots(16,40);await sleep(3000);await s.measure('after change to '+m.slice(3),p,16)}await s.srv(['stop'])}
 if(what==='client')for(const j of jobs){const s=server(+process.env.FIRST||25),b=Math.max(0,j.n-1); // the host is one of the players
   const p=await s.start(j.gt,j.map,b,{name:'Tester',com_maxfps:250,r_swapInterval:0,test_host:'axis'},{HOSTED:'1',MOD:'mod,tests/skirmish'});await s.srv(['wait','InitGame','40']);await s.bots(b,45);await sleep(6000);if(!/SK;host;[^\n]*playing/.test(s.rd('games_mp.log')))console.log('  the person of the window is only watching');await s.measure('hosting '+j.gt+' '+j.map.slice(3),p,j.n||1,{gt:j.gt,map:j.map});await s.srv(['rcon','quit']);await sleep(2500);await s.srv(['stop']);await sleep(1000)}
 if(what==='restart'){const kinds=[['without the mod',0,''],['with it, no bots',0,'mod'],['with 16 bots',16,'mod']];let next=0;const todo=maps.flatMap(map=>kinds.map(k=>({map,k})));
  await Promise.all(Array.from({length:Math.min(todo.length,+process.env.JOBS||6)},async(_,k)=>{await sleep(k*1500);while(next<todo.length){const {map,k:[label,n,mod]}=todo[next++],s=server((+process.env.FIRST||25)+k),p=await s.start('tdm',map,n,mod?{}:{sv_fps:RATE},{MOD:mod});await s.srv(['wait','InitGame','25']);if(n)await s.bots(n,40);await sleep(4000);
   const times=[];for(let i=0;i<5;i++){const cl=path.join(s.home,'codbots','console_mp.log'),from=fs.statSync(cl).size;await s.srv(['rcon','map_restart']);await sleep(n?9000:3000);const v=[...s.rd('console_mp.log').slice(from).matchAll(/frame:\d+ all:\s*-?\d+ sv:\s*(-?\d+)/g)].map(m=>+m[1]);times.push(Math.max(...v.slice(1).map((x,i)=>v[i]-x).filter(x=>x<5000)))}
   await s.srv(['stop']);rows.push({map,label,times});console.log(`${map.slice(3).padEnd(11)} ${label.padEnd(17)} longest pass at a restart: ${times.join(', ')} ms`);save()}}))}
 if(what==='long')await LONG();
 save()})();
