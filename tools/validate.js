// Runs one windowed validation scenario. Started by the .cmd files in validate/.
const {execFileSync}=require('child_process'),fs=require('fs'),path=require('path');
const root=path.resolve(__dirname,'..'),scenario=process.argv[2],INST='20',home=path.join(root,'testenv',INST);
const smoke=process.env.VALIDATE_SMOKE==='1'; // automated check: closes the game by itself
if(!smoke)process.env.PLAYER='1'; // somebody is playing: nothing closes their window for them
const sleep=ms=>new Promise(r=>setTimeout(r,ms)),say=(...x)=>console.log(...x);
const srv=(args,env={})=>execFileSync(process.execPath,[path.join(__dirname,'server.js'),...args],{env:{...process.env,INST,...env},encoding:'utf8'}).trim();
const log=()=>{try{return fs.readFileSync(path.join(home,'codbots','games_mp.log'),'latin1')}catch{return ''}};
const alive=p=>{try{process.kill(p,0);return true}catch{return false}};
const running=()=>execFileSync('tasklist',['/FI','IMAGENAME eq CoDMP.exe','/FO','CSV','/NH'],{encoding:'utf8'}).split('\n').filter(l=>/CoDMP/i.test(l)).length;
let server=0,client=0,seen=0;
function report(){ // print new result lines as they arrive
  const lines=log().split('\n');for(const l of lines.slice(seen)){
    const m=l.match(/[TV];(PASS|FAIL|INFO);([^;]*);?(.*)/);if(m)say(`  ${m[1]}  ${m[2].padEnd(14)} ${m[3].replace(/;/g,', ')}`);
    const k=l.match(/ K;\d+;\d+;\w*;([^;]*);\d+;-?\d+;\w*;([^;]*);([^;]*)/);if(k)say(`        ${k[2]||'world'} killed ${k[1]} (${k[3]})`);
    const j=l.match(/CODBOTS;(.*)/);if(j)say('        mod: '+j[1].replace(/;/g,', '));}
  seen=Math.max(0,lines.length-1);}
async function until(re,sec,also){const end=Date.now()+sec*1000;while(Date.now()<end){report();if(re.test(log()))return true;if(!alive(server))throw Error('the server closed');if(client&&!alive(client))throw Error('the game window was closed before the test finished');if(also)also();await sleep(250)}return false}
const status=t=>{say('\n  '+t);const r=srv(['rcon','status']).split('\n').slice(3).filter(l=>l.trim()).map(l=>'    slot '+l.trim().split(/\s+/)[0]+'  '+l.trim().split(/\s+/).slice(4,-4).join(' ').replace(/\^7/,'')+(/ (ZMBI|CNCT) /.test(l)?'  STUCK':''));say(r.length?r.join('\n'):'    (empty)')};
const close=pid=>require('./gamewindow.js').close(pid);
const openClient=()=>{client=+srv(['client']);say('  Game window opening and joining the test server...')};
const start=(mods,env,args)=>{server=+srv(['start','+set','g_gametype','tdm',...args],{MOD:mods,...env})};
const awe=()=>{ // your AWE settings without the password line
  const t=fs.readFileSync(path.join(root,'CoD1','Call of Duty Game of the Year Edition','Main','awe_mod.cfg'),'latin1').split('\n').filter(l=>!/rcon|password/i.test(l)).join('\n');
  const f=path.join(root,'testenv','awe_user.cfg');fs.writeFileSync(f,t);return f};
const OTTO=['+set','codbots_profile1','Otto role=rifleman team=axis'];
const HOST=['+set','monkeytoy','0','+set','con_restricted','0'];
const S={
 async manage(){
  say('You host a match and manage the bots from the console. Uses your awe_mod.cfg settings.\n');
  start('mod',{HOSTED:'1',CFG:awe()},['+exec','test_user.cfg','+set','name','Tester',...HOST,'+set','codbots_fill','8','+set','codbots_profile1','Otto Krause role=sniper difficulty=veteran','+map','mp_carentan']);client=server;
  if(!await until(/CODBOTS;joined/,60))throw Error('no bot joined within 60 seconds');
  say(['  The match is filling up to 8 players, counting you. Pick a team and a weapon.','  Then open the console with the key left of 1 (~ or ^) and try these:','','    codbots_report 1              everything as it is now','    codbots_add 2                 two more bots             codbots_add 2axis','    codbots_remove 3              three fewer               codbots_remove Otto','    codbots_count 5               always five bots          codbots_fill 8','    codbots_axis 6                six against you           (then codbots_allies 0)','    codbots_lock axis             they must stay there      codbots_balance 1','    codbots_lock none             now they may be moved, and the teams even out','    codbots_remove Tester         refused, because that is you','    codbots_fill many             a mistake: see what it says','    codbots_help 1                all commands','','  What the mod does shows here. Close the game window when you are done.\n'].join('\n'));
  if(smoke){await sleep(9000);srv(['rcon','codbots_report','1']);await sleep(3000);report();srv(['rcon','quit']);await sleep(3000);return}
  while(alive(server)){report();await sleep(500)}report();},
 async play(){
  say('Match hosted from the game itself, with your awe_mod.cfg settings.\n  1. Close the server info, choose the AMERICAN team and pick a weapon.\n  2. Otto (Axis) is moved near you and walks straight at you. He has no routes yet, so walls can stop him.\n  3. Close the game window when you are done.\n');
  start('mod,tests/watch,tests/play',{HOSTED:'1',CFG:awe()},['+exec','test_user.cfg','+set','name','Tester',...OTTO,'+set','codbots_add','1','+map','mp_carentan']);client=server;
  if(!await until(/CODBOTS;joined/,60))throw Error('Otto did not join within 60 seconds');
  if(smoke){await until(/V;INFO/,15);srv(['rcon','quit']);await sleep(3000);report();return}
  while(alive(server)){report();await sleep(500)}report();},
 async acceptance(){
  say('Acceptance test on a dedicated server. The camera follows Otto; you do not need to press anything.\n');
  start('mod,tests/watch,tests/m1',{},[...OTTO,'+set','scr_awe_mortar','0','+set','test_watch','2','+map','mp_carentan']);await until(/InitGame/,20);await sleep(2000);openClient();
  if(!await until(/T;KICKME|T;END/,150))throw Error('the test did not finish');
  srv(['rcon','clientkick',(log().match(/J;\d+;(\d+);Otto/)||[,'0'])[1]]);await until(/T;END/,30);report();
  const p=(log().match(/T;PASS/g)||[]).length,f=(log().match(/T;FAIL/g)||[]).length;say(`\n  RESULT: ${p} passed, ${f} failed`);},
 async takeover(){
  say("You take over the slot Otto just left.\n  1. Close the server info, choose a team and pick a weapon.\n  2. Follow the instructions on screen.\n");
  start('mod,tests/watch,tests/takeover',{},['+set','scr_awe_mortar','0',...OTTO,'+set','codbots_add','1','+set','test_slot','0','+map','mp_carentan']);
  if(!await until(/CODBOTS;joined/,30))throw Error('Otto did not join');status('Before: Otto is playing');
  srv(['rcon','clientkick','0']);await until(/CODBOTS;released/,10);await sleep(4000);status('After kicking him');openClient();
  if(smoke){await until(/V;(PASS|FAIL);input_cleared/,60);return}
  if(!await until(/V;END/,600))throw Error('timed out');},
 async mapchange(){
  say('Map change and restart on a dedicated server. The camera follows Otto; you do not need to press anything.\n');
  start('mod,tests/watch',{},['+set','scr_awe_mortar','0',...OTTO,'+set','codbots_add','1','+map','mp_carentan']);await until(/CODBOTS;joined/,30);openClient();
  await until(/J;\d+;\d+;Tester/,60);await sleep(5000);status('Carentan');
  let n=()=>(log().match(/CODBOTS;joined/g)||[]).length,b;
  srv(['rcon','map','mp_brecourt']);for(let i=0;i<80&&n()<2;i++)await sleep(250);await sleep(6000);report();status('Brecourt: exactly one Otto, back by himself');
  b=n();srv(['rcon','map_restart']);for(let i=0;i<60&&n()===b;i++)await sleep(250);await sleep(3000);report();status('After map_restart: exactly one Otto, back on his team');},
 async routes(){
  say('Bots walk set routes on Carentan, Brecourt and Pavlov. The camera follows one after another; you do not need to press anything.\n');
  start('mod,tests/watch,tests/m2',{},['+set','scr_awe_mortar','0','+set','sv_maxclients','24','+set','test_watch','1','+map','mp_carentan']);await until(/InitGame/,20);await sleep(2000);openClient();
  const done=()=>(log().match(/T;END/g)||[]).length;let n=0;
  for(const m of ['mp_carentan','mp_brecourt','mp_pavlov']){if(n)srv(['rcon','map',m]);say('\n  '+m);const end=Date.now()+190000;while(done()<=n){report();if(!alive(server))throw Error('the server closed');if(!alive(client))throw Error('the game window was closed before the test finished');if(Date.now()>end)throw Error('timed out');await sleep(300)}report();n++;await sleep(3000);if(smoke&&n>=(+process.env.SMOKE_MAPS||3))break}
  const p=(log().match(/T;PASS/g)||[]).length,f=(log().match(/T;FAIL/g)||[]).length;say(`\n  RESULT: ${p} passed, ${f} failed`);},
 async combat(){
  say('Combat scenarios on Carentan, first Team Deathmatch and then Deathmatch. The camera follows Otto; you do not need to press anything.\n');
  let p=0,f=0;
  for(const [gt,part] of [['tdm','rules'],['tdm','survive'],['dm','rules']]){
    seen=0;start('mod,tests/watch,tests/m3',{},['+set','g_gametype',gt,'+set','scr_awe_mortar','0','+set','test_watch','1','+set','test_only',part,'+map','mp_carentan']);await until(/InitGame/,20);await sleep(1500);
    say('\n  '+(gt==='dm'?'Deathmatch':'Team Deathmatch'));if(!client||!alive(client))openClient();
    if(!await until(/T;END/,170))throw Error('timed out');report();p+=(log().match(/T;PASS/g)||[]).length;f+=(log().match(/T;FAIL/g)||[]).length;await sleep(2500);
    close(client);for(let i=0;i<20&&alive(client);i++)await sleep(250);client=0;srv(['stop']);await sleep(1500);server=0;if(smoke&&!process.env.SMOKE_FULL)break}
  say(`\n  RESULT: ${p} passed, ${f} failed`);},
 async bushes(){
  say('Bushes and hedges must block the bots\' view, although bullets still pass. The camera follows the bot; you do not need to press anything. About two minutes.\nEach round behind a bush ends with two seconds of the old behaviour (bushes ignored) for comparison, so you will see the bot react then.\n');
  let p=0,f=0;for(const m of ['mp_carentan','mp_brecourt']){seen=0;say('\n  '+m.slice(3)[0].toUpperCase()+m.slice(4));start('mod,tests/watch,tests/m3',{},['+set','scr_awe_mortar','0','+set','test_watch','1','+set','test_only','bush','+map',m]);await until(/InitGame/,20);await sleep(1500);openClient();
    if(!await until(/T;END/,150))throw Error('timed out');report();p+=(log().match(/T;PASS/g)||[]).length;f+=(log().match(/T;FAIL/g)||[]).length;await sleep(1500);close(client);for(let i=0;i<20&&alive(client);i++)await sleep(250);client=0;srv(['stop']);await sleep(1500);server=0}
  say(`\n  RESULT: ${p} passed, ${f} failed`);},
 async presets(){
  say('The four difficulty presets on the same encounters, then roles and named profiles. The camera follows a bot; you do not need to press anything. About five minutes.\n');
  const table=[],go=async(args,sec)=>{seen=0;start('mod,tests/watch,tests/m4',{},['+set','scr_awe_mortar','0','+set','sv_maxclients','20','+set','test_watch','1',...args,'+map','mp_carentan']);await until(/InitGame/,20);await sleep(1500);openClient();if(!await until(/T;END/,sec))throw Error('timed out');report();await sleep(2000);
    const g=log();close(client);for(let i=0;i<20&&alive(client);i++)await sleep(250);client=0;srv(['stop']);await sleep(1500);server=0;return g};
  for(const d of ['greenhorn','regular','hardened','veteran']){say('\n  '+d[0].toUpperCase()+d.slice(1));const g=await go(['+set','test_only','preset','+set','test_rounds','4','+set','codbots_difficulty',d],150),l=(g.match(/M4;[^\n]*/)||[''])[0],v=k=>+((l.match(new RegExp(';'+k+'=([\\d.]+)'))||[])[1]||0);
    const a=((l.match(/firsts=,([\d,]*)/)||[,''])[1]).split(',').map(Number).filter(Boolean).sort((x,y)=>x-y);table.push(`  ${d.padEnd(11)} first shot ${String((a[a.length>>1]||0)/1000).padStart(4)} s   hits ${String(Math.round(100*v('hits')/(v('shots')||1))).padStart(3)} %   went to cover ${v('covers')}x`);say(table[table.length-1]);if(smoke&&!process.env.SMOKE_FULL)break}
  if(!smoke||process.env.SMOKE_FULL){say('\n  Roles and profiles');const g=await go(['+set','test_only','roles','+set','test_team','axis'],200);say(`\n  RESULT: ${(g.match(/T;PASS/g)||[]).length} passed, ${(g.match(/T;FAIL/g)||[]).length} failed`)}
  say('\n  Presets, four encounters each (few enough that neighbours can swap places by chance):\n'+table.join('\n'));},
 async adapt(){
  say('Team-based adaptation. Three stand-ins for people win or lose scripted fights, and the bots facing them adjust. Then Deathmatch, where nothing may change.\nMost of this happens in the numbers below, not on screen. About four minutes.\n');
  start('mod,tests/watch,tests/m4',{},['+set','scr_awe_mortar','0','+set','sv_maxclients','20','+set','test_only','adapt','+set','test_watch','1','+map','mp_carentan']);await until(/InitGame/,20);await sleep(1500);openClient();
  if(!await until(/T;END/,280))throw Error('timed out');say('\n  Deathmatch, on the same server');srv(['rcon','g_gametype','dm']);srv(['rcon','map','mp_carentan']);if(!await until(/T;END[\s\S]*T;END/,150))throw Error('timed out');report();
  say(`\n  RESULT: ${(log().match(/T;PASS/g)||[]).length} passed, ${(log().match(/T;FAIL/g)||[]).length} failed`);},
 async skirmish(){
  const maps=['mp_carentan','mp_brecourt','mp_pavlov','mp_bocage','mp_chateau','mp_dawnville','mp_depot','mp_harbor','mp_hurtgen','mp_neuville','mp_powcamp','mp_railyard','mp_rocket','mp_ship','mp_stalingrad','mp_tigertown'],rl=require('readline'),ask=(t,d)=>new Promise(r=>{const q=rl.createInterface({input:process.stdin,output:process.stdout});q.question(t,x=>{q.close();r(+x||d)})});
  let pick=+process.env.SMOKE_PICK||0,mode=smoke?(+process.env.SMOKE_MODE||1):0;
  if(!mode)mode=await ask('Which mode?  1 Team Deathmatch   2 Deathmatch   3 Headquarters   4 Search and Destroy   5 Retrieval   6 Behind Enemy Lines   [1]: ',1);if(!pick){say('\n   1 Carentan      2 Brecourt      3 Pavlov        4 Bocage\n   5 Chateau       6 Dawnville     7 Depot         8 Harbor\n   9 Hurtgen      10 Neuville     11 POW Camp     12 Railyard\n  13 Rocket       14 Ship         15 Stalingrad   16 Tigertown'+(mode===4?'\n  (the game has no Search and Destroy on Chateau and Ship)':''));do pick=await ask('Which map?   [1]: ',1);while(mode===4&&(pick===5||pick===14))}
  let lvl=+process.env.SMOKE_LEVEL||0,ad=+process.env.SMOKE_ADAPT||0;if(!lvl)lvl=smoke?2:await ask('How tough?   1 Greenhorn   2 Regular   3 Hardened   4 Veteran   [2]: ',2);if(!ad)ad=smoke||mode===2?1:await ask('Should bots adjust to how you are doing?   1 No   2 Yes   [1]: ',1);
  const levels=['greenhorn','regular','hardened','veteran'],level=levels[Math.min(4,Math.max(1,lvl))-1];
  const m=maps[Math.min(maps.length,Math.max(1,pick))-1],dm=mode===2,hq=mode===3,sd=mode===4,re=mode===5,bel=mode===6,axis=/pavlov|stalingrad/.test(m),thieves=/dawnville|railyard|bocage|tigertown/.test(m);say('\n'+(dm?'Deathmatch':hq?'Headquarters':sd?'Search and Destroy':re?'Retrieval':bel?'Behind Enemy Lines':'Team Deathmatch')+' on '+m.slice(3)+' against '+level[0].toUpperCase()+level.slice(1)+' bots, with your awe_mod.cfg settings: '+(dm?'you against 7 bots.':bel?'you and 9 bots.':'4 Axis against 3 Allies and you.')+'\n  Close the server info, choose '+(dm?'either side':bel?'Axis, the only side there is to choose,':'the Allies')+' and pick a weapon. To watch instead, choose Spectator.\n'+(hq?'  The radio on the compass appears after 45 seconds. Stand next to it to set up your headquarters, or to shut down theirs.\n  Whoever dies comes back with the next wave.\n':'')+(sd?'  '+(axis?'The Axis attack here, so the Allies defend A and B':'The Allies attack here')+'. Attackers plant the bomb at A or B: stand there and hold the use key (F) for 5 seconds.\n  Defenders have 60 seconds to defuse it: look at it from close by and hold the use key for 10 seconds.\n  Whoever dies waits for the next round. If you join after the first 15 seconds of a round, you start with the next one.\n':'')+(re?'  '+(thieves?'The Axis are the thieves here, so the Allies guard the object':'The Allies are the thieves here')+'. The compass shows where it lies and where it has to go.\n  Thieves: look at it from close by and press the use key (F), then walk into the other place on the compass. Do not hold the key while carrying, that drops it.\n  Whoever dies waits for the next round. If you join after the first 15 seconds of a round, you start with the next one.\n':'')+(bel?'  The game makes one in three or four a hunted Ally, the others hunt them. Kill one and you take their place.\n  Hunters: the compass shows roughly where the hunted are, and is brought up to date every six seconds.\n  Hunted: every ten seconds alive and every kill are a point. You get better with time, so hide when you are hurt.\n':'')+'  The match ends at the score or time limit; close the game window whenever you like.\n');
  start('mod,tests/skirmish',{HOSTED:'1',CFG:awe()},['+set','g_gametype',dm?'dm':hq?'hq':sd?'sd':re?'re':bel?'bel':'tdm','+exec','test_user.cfg','+set','name','Tester','+set','test_axis',bel?'5':'4','+set','test_allies',bel?'4':'3','+set','codbots_difficulty',level,'+set','codbots_adapt',ad===2?'1':'0','+map',m]);client=server;
  if(!await until(/SK;ready/,60))throw Error('the bots did not join within 60 seconds');say('  All bots are in.\n');
  if(smoke){if((sd||re)&&!await until(/RestartGame[\s\S]*CODBOTS;nav;[\s\S]*CODBOTS;joined/,40))throw Error('the bots did not come back after the round restarted');await until(/ K;/,40);srv(['rcon','quit']);await sleep(3000);report();return}
  while(alive(server)){report();await sleep(500)}report();},
};
(async()=>{
  if(!S[scenario]){say('Unknown scenario');process.exit(2)}
  if(running()){say('Call of Duty is already running. The engine allows only one game window at a time.\nClose it first, then start this again.');process.exit(1)}
  try{await S[scenario]();if(client&&alive(client)&&!smoke){say('\n  Finished. Look around if you like, then close the game window.');while(alive(client))await sleep(500)}}
  catch(e){say('\n  STOPPED: '+e.message);process.exitCode=1;const c=path.join(home,'codbots','console_mp.log');say('  Log: '+c)}
  finally{if(smoke&&client&&alive(client)){close(client);await sleep(3000)}if(server&&alive(server)&&server!==client){srv(['stop']);say('  Test server stopped.')}}
})();
