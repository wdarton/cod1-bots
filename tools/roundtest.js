// node tools/roundtest.js : what has to survive from one round of Search and Destroy to the next, or of Retrieval (MODE=re). Teams swapped by AWE, settings per side and locks that follow, balancing between rounds, roles and weapons kept
const {spawn}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..');
const run=(args,env)=>new Promise(r=>{let o='';const p=spawn(process.execPath,[path.join(__dirname,'server.js'),...args],{env:{...process.env,...env}});p.stdout.on('data',d=>o+=d);p.on('close',()=>r(o.trim()))});
const GT=process.env.MODE||'sd',GO=GT==='re'?'RE;phase;play':'SD;phase;attack',END=GT==='re'?'RE;phase;over':'SD;phase;over';
const base=['+set','g_gametype',GT,'+set','scr_awe_mortar','0','+set',`scr_${GT}_scorelimit`,'0','+set',`scr_${GT}_roundlength`,'0.6','+set','codbots_navlog','1','+set','test_seconds','0'];
const flip=t=>t==='axis'?'allies':'axis',sizes=R=>[R.p.filter(x=>x.t==='axis').length,R.p.filter(x=>x.t==='allies').length].join(' to ');
const cases={
 swap:{set:['+set','scr_awe_team_swap','1','+set','test_axis','0','+set','test_allies','0','+set','codbots_axis','4','+set','codbots_allies','2','+set','codbots_lock','axis'],rounds:4,
  async after(env,T){const cv=async n=>((await run(['rcon',n],env)).match(/is:"([^"^]*)/)||[])[1]||'',all=async()=>[await cv('codbots_axis'),await cv('codbots_allies'),await cv('codbots_lock'),await cv('codbots_swapped')].join();const a=await all();await run(['rcon','map','mp_brecourt'],env);await new Promise(r=>setTimeout(r,14000));const b=await all();T(b==='4,2,axis,0'&&/1$/.test(a),`a new map starts with the settings as they were written: ${a} became ${b}`);const st=await cv('codbots_status');T(/axis 4 .*allies 2 /.test(st),'and with the bots on those sides: '+st.slice(0,150))},
  check(R,T){
  for(let i=1;i<R.length;i++){const a=R[i-1],b=R[i],moved=b.p.filter(x=>a.p.find(y=>y.n===x.n)?.t===flip(x.t)).length;T(moved===6,`round ${b.no}: ${moved} of 6 bots changed sides with the swap, now ${sizes(b)}`);T(b.ax===a.al&&b.al===a.ax&&b.lock===flip(a.lock),`round ${b.no}: settings follow (codbots_axis ${b.ax}, codbots_allies ${b.al}, codbots_lock ${b.lock})`)}
  if(R.length>2){const a=R[0],c=R[2],same=c.p.filter(x=>{const y=a.p.find(y=>y.n===x.n);return y&&y.t===x.t&&y.r===x.r&&y.w===x.w}).length;T(same>=5,`two swaps later ${same} of 6 have the role and weapon they had on this side`)}}},
 keep:{set:['+set','test_axis','4','+set','test_allies','4'],rounds:4,check(R,T){
  for(let i=1;i<R.length;i++){const a=R[i-1],b=R[i],y=n=>a.p.find(y=>y.n===n);T(b.p.every(x=>y(x.n)&&y(x.n).t===x.t),`round ${b.no}: all on their team, ${sizes(b)}`);const same=b.p.filter(x=>y(x.n)&&y(x.n).r===x.r&&y(x.n).m===x.m).length;T(same>=7,`round ${b.no}: ${same} of 8 kept role and character`)}
  T(R.every(r=>r.p.every(x=>x.s==='playing'||x.d>0)),'everybody is in the match from the start of each round')}},
 balance:{set:['+set','test_axis','5','+set','test_allies','1','+set','codbots_balance','1','+set','codbots_balance_max','1'],rounds:3,check(R,T,g){
  T(R.slice(1).every(r=>sizes(r)==='3 to 3'),`uneven teams are evened out between rounds: ${R.map(sizes).join(', then ')}`);T(!/move;/.test(g.split(GO).slice(1).map(x=>x.split(END)[0]).join('')),'nobody is moved in the middle of a round')}},
};
const only=process.env.ONLY?process.env.ONLY.split(','):Object.keys(cases);
require('./pool.js').pool(only,async(name,i)=>{const c=cases[name],inst=String(+(process.env.FIRST||480)+i),env={INST:inst,MOD:'mod,tests/skirmish'},home=path.join(root,'testenv',inst);
 await run(['start',...base,...c.set,'+set','developer',process.env.DEV||'0','+map','mp_carentan'],env);const r=await run(['wait',`(RD;round[\\s\\S]*){${c.rounds}}${END}|ERROR:`,String(30+c.rounds*50)],env),late=[];if(c.after&&r==='matched')await c.after(env,(ok,s)=>late.push(`  ${ok?'PASS':'FAIL'}  ${s}`));await run(['stop'],env);
 const rd=f=>{try{return fs.readFileSync(path.join(home,'codbots',f),'latin1')}catch{return ''}},g=rd('games_mp.log'),e=(rd('console_mp.log').match(/\*+ script [\s\S]{0,300}/)||[''])[0];
 const R=[];for(const l of g.split('\n')){let m;if(m=/RD;round (\d+);codbots_axis (\w*);codbots_allies (\w*);codbots_lock (\w*)/.exec(l))R.push({no:m[1],ax:m[2],al:m[3],lock:m[4],p:[]});else if(m=/RDP;([^;]*);(\w+);([^;]*);([^;]*);([^;]*);(\w*);(\w+);deaths (\d+)/.exec(l))R[R.length-1].p.push({n:m[1],t:m[2],r:m[3],w:m[4],h:m[5],m:m[6],s:m[7],d:+m[8]})}
 const out=[`== ${name}: ${R.length} rounds${r==='matched'?'':' ('+r+')'}`],T=(ok,s)=>out.push(`  ${ok?'PASS':'FAIL'}  ${s}`);c.check(R,T,g);out.push(...late);if(e)out.push('  FAIL  script error: '+e);return out.join('\n')
}).then(r=>console.log(r.join('\n')));
