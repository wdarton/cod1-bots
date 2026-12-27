// node tools/m3test.js [only] [map...] : milestone 3 scenarios in Team Deathmatch and Deathmatch, headless
const {spawn}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..'),[only='',...m]=process.argv.slice(2),maps=m.length?m:['mp_carentan','mp_brecourt','mp_pavlov'];
const run=(args,env)=>new Promise(r=>{let o='';const p=spawn(process.execPath,[path.join(__dirname,'server.js'),...args],{env:{...process.env,...env}});p.stdout.on('data',d=>o+=d);p.on('close',()=>r(o.trim()))});
const jobs=[];for(const x of maps)for(const [g,o] of [['tdm','aim'],['tdm','far'],['tdm','nade'],['tdm','rules'],['tdm','survive'],['dm','rules'],...(x==='mp_pavlov'?[]:[['tdm','bush']])])if((!only||only==='all')&&!/far|nade/.test(o)||only===o)jobs.push([x,g,o]);
require('./pool.js').pool(jobs,async([map,gt,part],i)=>{const inst=String(+(process.env.FIRST||60)+i),home=path.join(root,'testenv',inst),env={INST:inst,MOD:(process.env.BASE||'mod')+',tests/watch,tests/m3'};
  const startArgs=['start','+set','g_gametype',gt,'+set','scr_awe_mortar','0','+set','test_only',part,...(part==='survive'?['+set','codbots_tactics','100']:/aim|far/.test(part)?['+set','codbots_tactics','0']:[]),'+map',map];await run(startArgs,env);const w=()=>run(['wait','T;END|script compile error|ERROR:','115'],env);let r=await w();
  if(/EXITED/.test(r)||!fs.existsSync(path.join(home,'codbots','games_mp.log'))){await run(['stop'],env);await new Promise(q=>setTimeout(q,1500+i*300));await run(startArgs,env);r=await w()} // start-up clash between servers: try once more
 await run(['stop'],env);
  const rd=f=>{try{return fs.readFileSync(path.join(home,'codbots',f),'latin1')}catch{return ''}},g=rd('games_mp.log'),c=rd('console_mp.log');
  return `== ${gt} ${map} ${part} (${r}): ${(g.match(/T;PASS/g)||[]).length} passed, ${(g.match(/T;FAIL/g)||[]).length} failed\n`+g.split('\n').filter(l=>/T;(PASS|FAIL)/.test(l)).map(l=>'  '+l.trim().replace(/^[\d:]+ T;/,'').replace(/;/g,'  ')).join('\n')+'\n'+[...new Set((c.match(/\*+ script [\s\S]*?\n\*{20,}/g)||[]).map(e=>e.split('\n').slice(1,4).join('\n')))].slice(0,4).join('\n--\n');
}).then(r=>console.log(r.join('\n')));
