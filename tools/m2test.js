// node tools/m2test.js [map...] : milestone 2 acceptance on all maps, headless. ONLY=open or ONLY=blocked runs half of it, FIRST= sets the first instance number
const {spawn}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..'),maps=process.argv.length>2?process.argv.slice(2):['mp_carentan','mp_brecourt','mp_pavlov'];
const run=(args,env)=>new Promise(r=>{let o='';const p=spawn(process.execPath,[path.join(__dirname,'server.js'),...args],{env:{...process.env,...env}});p.stdout.on('data',d=>o+=d);p.on('close',()=>r(o.trim()))});
// one server per map for open routes and cover, plus one per blocked-route case
const ONLY=process.env.ONLY;const cases=fs.readFileSync(path.join(root,'tests/m2/maps/MP/gametypes/_codbots_cases.gsc'),'utf8'),jobs=[];for(const m of maps){jobs.push([m,'']);const b=cases.split('case "').find(p=>p.startsWith(m))||'';for(const c of b.matchAll(/go\("(blocked\w+)"/g))jobs.push([m,c[1]])}
const {pool}=require('./pool.js');jobs.sort((a,b)=>!!a[1]-!!b[1]);
pool(jobs.filter(j=>!ONLY||(j[1]||'open').startsWith(ONLY)),async([map,only],i)=>{const inst=String(+(process.env.FIRST||50)+i),home=path.join(root,'testenv',inst),env={INST:inst,MOD:(process.env.BASE||'mod')+',tests/watch,tests/m2'};
  await run(['start','+set','g_gametype','tdm','+set','scr_awe_mortar','0','+set','sv_maxclients','24',...(only?['+set','test_case',only]:[]),'+map',map],env);const r=await run(['wait','T;END|ERROR:','100'],env);await run(['stop'],env);
  const rd=f=>{try{return fs.readFileSync(path.join(home,'codbots',f),'latin1')}catch{return ''}},g=rd('games_mp.log');
  return `== ${map} ${only||'open routes and cover'} (${r}): ${(g.match(/T;PASS/g)||[]).length} passed, ${(g.match(/T;FAIL/g)||[]).length} failed, script errors ${(rd('console_mp.log').match(/\* script runtime error/g)||[]).length}\n`+g.split('\n').filter(l=>/T;(PASS|FAIL|INFO)/.test(l)).map(l=>'  '+l.trim().replace(/^[\d:]+ T;/,'').replace(/;/g,'  ')).join('\n')+(rd('console_mp.log').match(/\*+ script [\s\S]{0,300}/)||[''])[0]
}).then(r=>console.log(r.join('\n')));
