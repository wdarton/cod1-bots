// node tools/navgen.js mp_carentan mp_brecourt ... : builds route files in parallel (3 at a time) into mod/nav
const {spawn}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..');
const run=(args,env)=>new Promise(r=>{let o='';const p=spawn(process.execPath,[path.join(__dirname,'server.js'),...args],{env:{...process.env,...env}});p.stdout.on('data',d=>o+=d);p.on('close',()=>r(o))});
const maps=process.argv.slice(2);let next=0;
async function worker(w){await new Promise(r=>setTimeout(r,w*1500));while(next<maps.length){const m=maps[next++],inst=String(30+w),home=path.join(root,'testenv',inst),env={INST:inst,MOD:'mod,tests/navgen'};
  await run(['start','+set','g_gametype','tdm','+set','scr_awe_mortar','0',...(process.env.NAVDEBUG?['+set','codbots_navdebug','1']:[]),'+map',m],env);
  const r=(await run(['wait','NG;built|script (compile|runtime) error|ERROR:|damaged|out of memory','90'],env)).trim();await run(['stop'],env);
  const rd=f=>{try{return fs.readFileSync(path.join(home,'codbots',f),'latin1')}catch{return ''}};
  console.log(`== ${m} (${r})\n`+rd('games_mp.log').split('\n').filter(l=>/NG;/.test(l)).join('\n')+'\n'+rd('console_mp.log').split('\n').filter(l=>/^CodBots: |^PS|^TR|runtime error/.test(l)).join('\n'));
  const src=path.join(home,'base','codbots','nav',m+'.nav');if(fs.existsSync(src)&&/matched/.test(r)){fs.mkdirSync(path.join(root,'mod','nav'),{recursive:true});fs.copyFileSync(src,path.join(root,'mod','nav',m+'.nav'));console.log(fs.statSync(src).size+' bytes')}}}
Promise.all([0,1,2].map(worker));
