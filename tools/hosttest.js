// node tools/hosttest.js [mode] [restarts] : a match hosted from the game window, the way a player does it, over several restarts. Opens a window for about a minute.
// AXIS= ALLIES= how many bots, HOST=axis or allies: the player of the window joins that side. MAP= the map, NEXT= a map to change to at the end, LONG= seconds to go on playing, with your own AWE settings and rounds of full length
// Dedicated servers do not show this kind of mistake: only the game window has a player of its own in it, and that changes which files may be read.
const {execFileSync}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..'),INST=process.env.INST||'21',home=path.join(root,'testenv',INST),env={...process.env,INST,MOD:'mod,tests/skirmish',HOSTED:'1',LOGFILE:'2',...(process.env.LONG?{CFG:'testenv/awe_user.cfg'}:{})};
const srv=a=>{try{return execFileSync(process.execPath,[path.join(__dirname,'server.js'),...a],{env,encoding:'utf8'}).trim()}catch(e){return String(e.stdout||e.message).trim()}},sleep=ms=>new Promise(r=>setTimeout(r,ms)),glog=()=>{try{return fs.readFileSync(path.join(home,'codbots','games_mp.log'),'latin1')}catch{return ''}};
let bad=0;const bots=+(process.env.AXIS||3)+ +(process.env.ALLIES||3);const T=(n,ok,x)=>{if(!ok)bad++;console.log(`  ${ok?'PASS':'FAIL'}  ${n}  ${x}`)};
const until=async(f,sec)=>{for(const e=Date.now()+sec*1000;Date.now()<e;await sleep(300))if(f(glog()))return true;return false};
// after each restart: did our scripts start, did all bots take up their work, and do they go somewhere?
const spans=g=>g.split(/InitGame:/).slice(1).map(s=>({ours:/CODBOTS;nav;/.test(s),joined:new Set([...s.matchAll(/CODBOTS;joined;slot=(\d+)/g)].map(m=>m[1])).size,routes:new Set([...s.matchAll(/NAV;route;(\d+);/g)].map(m=>m[1])).size}));
(async()=>{const mode=process.argv[2]||'sd',ROUNDS=mode==='sd'||mode==='re',want=+(process.argv[3]||3);
 // the game reads only about 32 commands from its command line, so no more than needed
 const set=o=>Object.entries(o).flatMap(([k,v])=>['+set',k,v]),long=process.env.LONG;
 srv(['start','+set','g_gametype',mode,...(long?['+exec','test_user.cfg']:[]),...set({name:'Tester',codbots_navlog:'1',test_axis:process.env.AXIS||'3',test_allies:process.env.ALLIES||'3',test_host:process.env.HOST||'',...(long?{}:{scr_awe_mortar:'0',[`scr_${ROUNDS?mode:'sd'}_roundlength`]:'0.4',[`scr_${ROUNDS?mode:'sd'}_scorelimit`]:'0'})}),'+map',process.env.MAP||'mp_carentan']);
 await until(g=>/SK;ready/.test(g),40);
 if(!ROUNDS)for(let i=1;i<want;i++){await sleep(9000);srv(['rcon','map_restart'])}
 if(process.env.LONG)await sleep(+process.env.LONG*1000);else await until(g=>{const s=spans(g),n=ROUNDS?want+1:want;return s.length>n||s.length===n&&s[n-1].routes>=5},25+want*34);await sleep(9000);if(process.env.NEXT){srv(['rcon','map',process.env.NEXT]);await sleep(16000)}const all=spans(glog()),R=process.env.NEXT?[...all.slice(0,want),all[all.length-1]]:all.slice(0,want+1),h=/SK;host;[^\n]*/.exec(glog());
 srv(['rcon','quit']);await sleep(2500);srv(['stop']);
 if(process.env.HOST)T('player_of_the_window_plays',!!h&&/playing/.test(h[0]),h?h[0]:'did not join');
 T('several_starts',R.length>=want,`${R.length} starts of the scripts in one ${mode} match`);R.forEach((r,i)=>T(`start_${i+1}`,r.ours&&r.joined>=bots&&r.routes>=(i===R.length-1||i===0?1:5),`our scripts ${r.ours?'running':'NOT RUNNING'}, ${r.joined} of ${bots} bots at work, ${r.routes} have gone somewhere`));
 if(process.env.LONG){const g=glog(),still=(g.match(/CODBOTS;(stuck|wedged);[^;]*;at [^;]*;[^;]*/g)||[]);T('nobody_stands_still',!still.length,still.length?still.join(' | '):'no bot stood still for 20 seconds without a reason');const e=(fs.readFileSync(path.join(home,'codbots','console_mp.log'),'latin1').match(/script runtime error \*/g)||[]).length;T('no_script_errors',!e,e+' script errors')}
 console.log(bad?`${bad} FAILED`:'all passed');process.exitCode=bad?1:0})();
