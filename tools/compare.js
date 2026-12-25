// node tools/compare.js [map] : bot and a real (unattended, windowed) game client fire the same shots; prints both
const {execFileSync,spawnSync}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..'),map=process.argv[2]||'mp_brecourt',env={...process.env,INST:'21',MOD:'mod,tests/watch,tests/compare'},home=path.join(root,'testenv','21');
const srv=(a,x={})=>{try{return execFileSync(process.execPath,[path.join(__dirname,'server.js'),...a],{env:{...env,...x},encoding:'utf8'}).trim()}catch(e){return String(e.stdout||e.message).trim()}};
srv(['start','+set','g_gametype','tdm','+set','scr_awe_mortar','0','+map',map]);console.log('server',srv(['wait','InitGame','20']));
fs.copyFileSync(path.join(root,'tests/compare/autoplay.cfg'),path.join(home,'base','codbots','autoplay.cfg'));
const c=+srv(['client'],{CLIENT_ARGS:'+exec autoplay.cfg'});console.log('result',srv(['wait','CP;END|ERROR:','95']));
const g=fs.readFileSync(path.join(home,'codbots','games_mp.log'),'latin1');spawnSync('powershell',['-NoProfile','-Command',`$p=Get-Process -Id ${c} -ErrorAction SilentlyContinue; if($p){[void]$p.CloseMainWindow(); if(-not $p.WaitForExit(6000)){ $p.Kill(); [void]$p.WaitForExit(3000) }}`]);srv(['unmark',String(c)]);
const R={};for(const l of g.matchAll(/CP;(bot|human);([^;\n]+);([^\n]*)/g))(R[l[2]]??={})[l[1]]=l[3].trim();for(const k in R)console.log(k.padEnd(18),'bot:  ',R[k].bot||'-','\n'.padEnd(19),'human:',R[k].human||'-');
srv(['stop']);
