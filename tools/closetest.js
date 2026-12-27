// node tools/closetest.js : do tests clean up after themselves? Ends games and tests in every rude way and checks that nothing
// stays open, that the next game starts without the safe-mode question, and that the game folder is never touched.
const {spawn,execFileSync}=require('child_process'),fs=require('fs'),path=require('path'),g=require('./gamewindow.js');const root=path.resolve(__dirname,'..'),game=path.join(root,'CoD1','Call of Duty Game of the Year Edition'),INST='190',home=path.join(root,'testenv',INST),run=path.join(home,'run');
const sleep=ms=>new Promise(r=>setTimeout(r,ms)),T=(n,ok,x)=>{console.log(`  ${ok?'PASS':'FAIL'}  ${n}  ${x}`);if(!ok)process.exitCode=1},srv=(a,e={})=>{try{return execFileSync(process.execPath,[path.join(__dirname,'server.js'),...a],{env:{...process.env,INST,MOD:'mod',...e},encoding:'utf8'}).trim()}catch(x){return String(x.stdout||x.message).trim()}};
const mark=d=>fs.existsSync(path.join(d,g.MARK)),ours=()=>g.games().filter(x=>x.inst===INST),HOST=['start','+set','g_gametype','tdm','+set','codbots_count','2','+map','mp_carentan'],until=async(f,s)=>{for(let i=0;i<s*2;i++){if(await f())return true;await sleep(500)}return false};
const listing=()=>fs.readdirSync(game).sort().join();let touched=false;const before=listing(),watch=setInterval(()=>{if(mark(game)||listing()!==before)touched=true},200);
// a stand-in for a test script that opens a game and then hangs
if(process.argv[2]==='hang'){console.log(srv(HOST,process.argv[3]==='server'?{}:{HOSTED:'1',...(process.argv[3]?{PLAYER:'1'}:{})}));setInterval(()=>{},1000);clearInterval(watch)}
else(async()=>{
 if(g.games().some(x=>x.window)){console.log('A game window is open. Close it first.');process.exit(1)}
 const up=async()=>{const p=+srv(HOST,{HOSTED:'1'}).split('\n').pop();const ok=await until(()=>/CODBOTS;joined/.test((()=>{try{return fs.readFileSync(path.join(home,'codbots','games_mp.log'),'latin1')}catch{return ''}})()),25);return{p,ok}};
 let a=await up();T('opens',a.ok&&mark(run),'the game runs, its marker is in the test folder');
 const how=srv(['stop']);T('closes_properly',/stopped/.test(how)&&!g.alive(a.p)&&!mark(run),how+', no marker left');
 a=await up();process.kill(a.p);await until(()=>!g.alive(a.p),5);const left=mark(run);T('a_crash_leaves_the_marker',left,'as expected: this is what makes the game ask');
 a=await up();T('starts_again_after_a_crash',a.ok,'no safe-mode question: bots joined'+(a.ok?'':' NOT'));srv(['stop']);
 let h=spawn(process.execPath,[__filename,'hang'],{stdio:'ignore'});await until(()=>ours().length,20);await sleep(4000);const p=ours()[0]?.pid;h.kill();const t=Date.now();const gone=await until(()=>!ours().length,30);T('interrupted_test',!!p&&gone&&!mark(run),`the guard closed its game ${((Date.now()-t)/1000).toFixed(0)} s later`);
 h=spawn(process.execPath,[__filename,'hang','server'],{stdio:'ignore'});await until(()=>ours().length,20);await sleep(3000);h.kill();T('interrupted_test_without_a_window',await until(()=>!ours().length,30),'the guard stopped its server');
 h=spawn(process.execPath,[__filename,'hang','player'],{stdio:'ignore'});await until(()=>ours().length,20);await sleep(4000);h.kill();await sleep(9000);const stays=ours().length===1;const no=srv(HOST,{HOSTED:'1',INST:'191'});T('your_own_window_is_left_alone',stays&&/Close it first/.test(no)&&ours().length===1,'still open after its script ended; another test says: '+no.split('\n').pop());for(const x of ours())g.close(x.pid,()=>srv(['rcon','quit']));
 clearInterval(watch);T('nothing_left',!ours().length&&!mark(run),'no game running, no marker');T('game_folder_untouched',!touched&&listing()===before,'no marker and no other file ever appeared in the game folder');
})();
