// Launch / query / stop an isolated loopback CoDMP dedicated server.
// node tools/server.js start [+set k v ...] | client | rcon <cmd> | wait <text> <seconds> | log [n] | games | stop | close <process>
// MODDIR=folder tries another copy of the mod in place of mod/, for example while tests are running on that one.
// LOOSE=1 leaves the scripts as single files; see pack.js for why that does not do for a game hosted in a window.
// UPDATES=20 runs it at the game's own rate instead of the mod's 40 updates a second. How games are closed: gamewindow.js
const {spawn}=require('child_process'),dgram=require('dgram'),fs=require('fs'),path=require('path'),win=require('./gamewindow.js');
const root=path.resolve(__dirname,'..'),game=path.join(root,'CoD1','Call of Duty Game of the Year Edition');
const inst=+(process.env.INST||0),home=path.join(root,'testenv',String(inst)),pidf=path.join(home,'server.pid');
const port=28990+inst,pw=process.env.BIND?require('crypto').randomBytes(12).toString('hex'):'localtest'; // loopback-only test server, not a real credential; random if it can be reached from the network
const WINDOW=['+set','r_fullscreen','0','+set','r_mode','-1','+set','r_customwidth','1280','+set','r_customheight','720','+set','vid_xpos','60','+set','vid_ypos','60','+set','com_introplayed','1','+set','cl_punkbuster','0'];
const [cmd,...a]=process.argv.slice(2);
function findLogs(d){let r=[];for(const e of fs.readdirSync(d,{withFileTypes:true})){const p=path.join(d,e.name);if(e.isDirectory())r.push(...findLogs(p));else if(/console.*\.log$/i.test(e.name))r.push(p)}return r}
if(cmd==='start'){
  // a server left over from an interrupted run would hold this instance's port
  try{const old=+fs.readFileSync(pidf,'utf8');if(win.alive(old)&&win.games().some(g=>g.pid===old&&g.inst===String(inst)))win.close(old)}catch{}
  const hosted=!!process.env.HOSTED;if(hosted)try{win.makeRoom()}catch(e){console.log(e.message);process.exit(3)}const cwd=win.runDir(inst);
  // The engine loads the mod DLL from <fs_basepath>/<fs_game>, so give each instance its own base folder:
  // hard links to the read-only .pk3 files plus a copy of the mod. The real install is never written to.
  const base=path.join(home,'base');fs.mkdirSync(path.join(base,'main'),{recursive:true});fs.mkdirSync(path.join(home,'codbots'),{recursive:true});
  for(const p of fs.readdirSync(path.join(game,'Main')).filter(p=>/\.pk3$|_mp_x86\.dll$/i.test(p))){const t=path.join(base,'main',p);if(!fs.existsSync(t))fs.linkSync(path.join(game,'Main',p),t)}
  fs.rmSync(path.join(base,'codbots'),{recursive:true,force:true});fs.rmSync(path.join(home,'codbots','maps'),{recursive:true,force:true});fs.rmSync(path.join(home,'codbots','game_mp_x86.dll'),{force:true});
  for(const m of (process.env.MOD||'').split(',').filter(Boolean))fs.cpSync(path.resolve(root,m==='mod'&&process.env.MODDIR||m),path.join(base,'codbots'),{recursive:true});
  if(process.env.LOOSE!=='1')require('./pack.js').pack(path.join(base,'codbots')); // one archive, as released
  for(const f of ['games_mp.log'])fs.rmSync(path.join(home,'codbots',f),{force:true});
  for(const l of findLogs(home))fs.unlinkSync(l);
  if(process.env.CFG){fs.copyFileSync(path.resolve(root,process.env.CFG),path.join(home,'codbots','test_user.cfg'))}
  const args=[...(process.env.UPDATES?['+set','codbots_updates',process.env.UPDATES]:[]),...(process.env.HOSTED?['+set','dedicated','0',...WINDOW]:['+set','dedicated','1']),'+set','net_ip',process.env.BIND||'127.0.0.1','+set','net_port',port,'+set','fs_basepath',path.join(home,'base'),'+set','fs_homepath',home,'+set','fs_game','codbots',
   '+set','rconpassword',pw,'+set','logfile',process.env.LOGFILE||'2','+set','sv_punkbuster','0','+set','g_logSync','1','+set','sv_maxclients','16',...a];
  // Two servers starting at the same moment can make one quit before it opens its log, so check and retry.
  (function go(tries){const p=spawn(path.join(game,'CoDMP.exe'),args.map(String),{cwd,detached:true,stdio:'ignore'});fs.writeFileSync(pidf,String(p.pid));let gone=false;p.on('exit',()=>gone=true);
    setTimeout(()=>{if(gone&&tries>0)return setTimeout(()=>go(tries-1),400+Math.random()*800);win.register(p.pid,hosted,inst);console.log(p.pid);p.unref();process.exit(0)},1500)})(5);
}else if(cmd==='client'){ // windowed game that joins this instance's server, with its own settings folder
  try{win.makeRoom()}catch(e){console.log(e.message);process.exit(3)}
  const ch=path.join(home,'client');fs.mkdirSync(ch,{recursive:true});
  let cb=path.join(home,'base'),mod=['+set','fs_game','codbots'];if(process.env.PLAIN){cb=path.join(root,'testenv','plainbase');mod=['+set','cl_allowdownload',process.env.DOWNLOAD?'1':'0'];fs.mkdirSync(path.join(cb,'main'),{recursive:true});for(const x of fs.readdirSync(path.join(home,'base','main'))){const t=path.join(cb,'main',x);if(!fs.existsSync(t))fs.linkSync(path.join(home,'base','main',x),t)}}
  const p=spawn(path.join(game,'CoDMP.exe'),[...WINDOW,'+set','fs_basepath',cb,'+set','fs_homepath',process.env.PLAIN?path.join(ch,'plain'):ch,...mod,'+set','name','Tester','+connect',(process.env.ADDR||'127.0.0.1')+':'+port,...(process.env.CLIENT_ARGS||'').split(' ').filter(Boolean)],{cwd:win.runDir(inst),detached:true,stdio:'ignore'});
  fs.writeFileSync(path.join(home,'client.pid'),String(p.pid));win.register(p.pid,true,inst);console.log(p.pid);p.unref();
}else if(cmd==='rcon'){
  const s=dgram.createSocket('udp4');let out='';
  s.on('message',m=>{out+=m.slice(4).toString('latin1').replace(/^print\n/,'')});
  s.send(Buffer.concat([Buffer.from([255,255,255,255]),Buffer.from(`rcon ${pw} ${a.join(' ')}`)]),port,'127.0.0.1');
  setTimeout(()=>{console.log(out||'(no reply)');s.close()},700);
}else if(cmd==='log'){
  for(const l of findLogs(home)){console.log('##',path.relative(root,l));console.log(fs.readFileSync(l,'latin1').split('\n').slice(-(+a[0]||60)).join('\n'))}
}else if(cmd==='wait'){ // wait <regex> <maxSeconds>: poll logs, exit as soon as it matches
  const re=new RegExp(a[0]),end=Date.now()+1000*(+a[1]||30);
  (function f(){let t='';for(const n of ['console_mp.log','games_mp.log'])try{t+=fs.readFileSync(path.join(home,'codbots',n),'latin1')}catch{}
    // our bots have names of their own, set by the library; as botN they are the game's, which cannot walk
    if(/CODBOTS;bot;slot=\d+;bot\d+;/.test(t)){console.log('LIBRARY NOT LOADED, see docs/retrieval.md');process.exitCode=3;return}
    if(re.test(t))return console.log('matched');let up=true;try{process.kill(+fs.readFileSync(pidf,'utf8'),0)}catch{up=false}if(!up){console.log('SERVER EXITED');process.exitCode=2;return}
    if(Date.now()>end){console.log('TIMEOUT');process.exitCode=1;return}setTimeout(f,200)})();
}else if(cmd==='games'){console.log(fs.readFileSync(path.join(home,'codbots','games_mp.log'),'latin1'))}
else if(cmd==='stop'){let p=0;try{p=+fs.readFileSync(pidf,'utf8')}catch{}
  // a match hosted in a window gets the console command first
  const quit=()=>require('child_process').execFileSync(process.execPath,[__filename,'rcon','quit'],{env:process.env,stdio:'ignore'}),c=win.read(p);
  const how=p&&win.alive(p)?win.close(p,c&&c.window?quit:undefined):'gone';fs.rmSync(pidf,{force:true});console.log(how==='closed'||(how==='stopped hard'&&!(c&&c.window))?'stopped':how);
}else if(cmd==='close')console.log(a.map(p=>win.close(p)).join());
