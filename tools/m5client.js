// node tools/m5client.js [guest|host] : milestone 5 with the real game (a window opens): a guest who tries the host's
// commands, and a host who types them in the console of their own match
const {execFileSync,spawnSync}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..'),what=process.argv[2]||'guest',INST='23',home=path.join(root,'testenv',INST),pw=(fs.readFileSync(path.join(__dirname,'server.js'),'latin1').match(/:'(\w+)'; \/\/ loopback/)||[])[1];
const env={...process.env,INST,MOD:'mod,tests/watch,tests/m5'},srv=(a,x={})=>{try{return execFileSync(process.execPath,[path.join(__dirname,'server.js'),...a],{env:{...env,...x},encoding:'utf8'}).trim()}catch(e){return String(e.stdout||e.message).trim()}},sleep=ms=>new Promise(r=>setTimeout(r,ms));
const log=f=>{try{return fs.readFileSync(path.join(home,'codbots',f),'latin1')}catch{return ''}},cv=n=>((srv(['rcon',n]).match(/is:"([^"^]*)/)||[])[1]||''),T=(n,ok,note)=>console.log(`  ${ok?'PASS':'FAIL'}  ${n}  ${note}`),show=()=>console.log(log('games_mp.log').split('\n').filter(l=>/T;(PASS|FAIL)/.test(l)).map(l=>'  '+l.trim().replace(/^[\d:]+ T;/,'').replace(/;/g,'  ')).join('\n'));
const closeWin=p=>spawnSync('powershell',['-NoProfile','-Command',`$p=Get-Process -Id ${p} -ErrorAction SilentlyContinue; if($p){[void]$p.CloseMainWindow(); if(-not $p.WaitForExit(6000)){ $p.Kill() }}`]);
(async()=>{
 if(what==='guest'){
  srv(['start','+set','g_gametype','tdm','+set','scr_awe_mortar','0','+set','sv_maxclients','10','+set','codbots_fill','6','+set','test_only','guest','+set','test_pw',pw,'+map','mp_carentan']);srv(['wait','InitGame','20']);fs.copyFileSync(path.join(root,'tests/m5/guest.cfg'),path.join(home,'base','codbots','guest.cfg'));
  const c=+srv(['client'],{CLIENT_ARGS:'+set logfile 2 +exec guest.cfg'}),r=srv(['wait','T;GUESTDONE|ERROR:|script compile','90']);show();const cl=(()=>{try{return fs.readFileSync(path.join(home,'client','codbots','console_mp.log'),'latin1')}catch{return ''}})();T('the_guest_really_typed',/guest console works/.test(log('games_mp.log')+log('console_mp.log')),'its chat line arrived');const no=cl.match(/[^\n]*(rconpassword|bad ?rcon|rcon)[^\n]*/gi);T('no_password_no_rcon',!!no,no?[...new Set(no.map(x=>x.trim()))].slice(0,3).join(' / '):'nothing logged ('+r+')');
  closeWin(c);const look=async(re,n)=>{let s='';for(let i=0;i<n;i++){await sleep(900);s=cv('codbots_status');if(re.test(s))break}return s};
  srv(['rcon','test_only','idle']);await sleep(700);const c2=+srv(['client']);let s=await look(/1 person \+ 3 bots/,40);T('another_person_joins',/1 person \+ 3 bots/.test(s),s);
  await sleep(800);srv(['rcon','map','mp_brecourt']);await sleep(9000);s=await look(/1 person \+ 3 bots/,30);T('map_change_with_a_person',/1 person \+ 3 bots/.test(s),s);
  await sleep(4000);closeWin(c2);s=await look(/0 people \+ 4 bots/,20);T('closes_the_game',/0 people \+ 4 bots/.test(s),s);srv(['stop']);
 }else{
  const sd=path.join(home,'codbots','screenshots');fs.rmSync(sd,{recursive:true,force:true});const p=+srv(['start','+set','g_gametype','tdm','+set','scr_awe_mortar','0','+set','name','Tester','+set','com_maxfps','60','+set','con_restricted','0','+set','monkeytoy','0','+set','test_only','idle','+map','mp_carentan'],{HOSTED:'1'}).split('\n').pop();srv(['wait','InitGame','30']);
  fs.copyFileSync(path.join(root,'tests/m5/hostplay.cfg'),path.join(home,'base','codbots','hostplay.cfg'));await sleep(4000);srv(['rcon','exec','hostplay.cfg']);srv(['wait','remove;refused;Tester|ERROR:','90']);await sleep(3000);
  const g=log('games_mp.log');for(const [n,re] of [['host_adds_two_to_a_team',/CODBOTS;add;2axis;codbots_count is now 2/],['host_adds_two_more',/CODBOTS;add;2;codbots_count is now 4/],['host_asks_for_a_report',/CODBOTS;report;/],['host_removes_one',/CODBOTS;remove;1;[^;\n]+;codbots_count is now 3/],['host_cannot_remove_a_person_by_mistake',/CODBOTS;remove;refused;Tester;Tester is a person/]]){const m=g.match(re);T(n,!!m,m?m[0]:'not seen')}
  T('status_now',/1 person \+ 3 bots/.test(cv('codbots_status')),cv('codbots_status'));srv(['rcon','quit']);await sleep(2500);closeWin(p);console.log('pictures:',fs.existsSync(sd)?fs.readdirSync(sd).map(f=>path.join('testenv',INST,'codbots','screenshots',f)).join(' '):'none');
 }
 const e=log('console_mp.log').match(/\*+ script [\s\S]{0,400}/);if(e)console.log(e[0]);
})();
