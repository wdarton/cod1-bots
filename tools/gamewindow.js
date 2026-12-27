// Opening and closing the game for tests, so that nothing is left behind.
//
// While a game window is open the game keeps a file __CoDMP in the folder it was started from, and deletes it when it closes
// properly. If the file is still there at the next start, the game asks about safe mode and waits. So:
//   - every test starts the game from a folder of its own, testenv/<instance>/run, never from the game folder. Whatever
//     happens to a test, your own game is not asked, and the test's folder is cleared before each start
//   - windows are closed the way the X does it, several times if need be, and only stopped hard after that
//   - every game a test starts is written down in testenv/running. tools/guard.js closes it if the test itself is gone,
//     for example because it was interrupted
const {execFileSync,spawn}=require('child_process'),fs=require('fs'),path=require('path');
const root=path.resolve(__dirname,'..'),env=path.join(root,'testenv'),list=path.join(env,'running'),MARK='__CoDMP';
const alive=p=>{try{process.kill(p,0);return true}catch(e){return e.code==='EPERM'}};
const nap=ms=>Atomics.wait(new Int32Array(new SharedArrayBuffer(4)),0,0,ms);
const ps=c=>{try{return execFileSync('powershell',['-NoProfile','-NonInteractive','-Command',c],{encoding:'utf8',windowsHide:true}).trim()}catch(e){return String(e.stdout||'').trim()}};
// every running CoDMP: process, whether it has a window, and the instance if a test started it
function games(){const o=ps(`Get-CimInstance Win32_Process -Filter "Name='CoDMP.exe'" | ForEach-Object { "$($_.ProcessId)\t$($_.CommandLine)" }`);
  return o.split(/\r?\n/).filter(Boolean).map(l=>{const[pid,c='']=l.split('\t'),m=c.toLowerCase().includes((env+path.sep).toLowerCase())&&c.match(/testenv[\\/]([\w]+)[\\/]?/i);return{pid:+pid,window:!/\+set dedicated [12]/.test(c),inst:m?m[1]:null}})}
const card=p=>path.join(list,p+'.json'),read=p=>{try{return JSON.parse(fs.readFileSync(card(p),'utf8'))}catch{return null}},forget=p=>fs.rmSync(card(p),{force:true});
// the folder to start the game from, without the leftovers of an earlier run
function runDir(inst){const d=path.join(env,String(inst),'run');fs.mkdirSync(d,{recursive:true});const m=path.join(d,MARK);try{if(!alive(fs.readFileSync(m).readUInt32LE(0)))fs.unlinkSync(m)}catch{}return d}
// Only one window can be open at a time. Closes one that a test left behind; never touches one of yours.
function makeRoom(){for(const g of games().filter(g=>g.window)){const c=read(g.pid);if(g.inst&&c&&c.by==='test'&&(!c.owner||!alive(c.owner)||c.owner===owner()))close(g.pid);else throw Error(g.inst&&c&&c.by==='test'?'another test has a game window open (process '+g.pid+')':'Call of Duty is open (process '+g.pid+'). Close it first, then start this again.')}}
// Who is responsible for a game: the test script that called server.js, or OWNER for shell scripts. 0 if nobody: then it runs until it is stopped.
function owner(){if(process.env.OWNER)return +process.env.OWNER;try{return /^"node/i.test(execFileSync('tasklist',['/FI','PID eq '+process.ppid,'/FO','CSV','/NH'],{encoding:'utf8',windowsHide:true}))?process.ppid:0}catch{return 0}}
function register(pid,window,inst,own=owner()){fs.mkdirSync(list,{recursive:true});fs.writeFileSync(card(pid),JSON.stringify({pid,window,inst:String(inst),by:process.env.PLAYER?'player':'test',owner:own}));if(own)spawn(process.execPath,[path.join(__dirname,'guard.js')],{detached:true,stdio:'ignore',windowsHide:true}).unref()}
// Closes a game and waits until it is gone. quit: a gentler way to try first, for a match that takes console commands.
const isGame=p=>{try{return /CoDMP/i.test(execFileSync('tasklist',['/FI','PID eq '+p,'/FO','CSV','/NH'],{encoding:'utf8',windowsHide:true}))}catch{return false}};
function close(pid,quit){pid=+pid;if(!pid||!alive(pid)||!isGame(pid)){forget(pid);return'gone'}const c=read(pid);let how='closed';
  if(quit){quit();for(let i=0;i<40&&alive(pid);i++)nap(150)}
  if(alive(pid)&&!(c&&!c.window))ps(`$p=Get-Process -Id ${pid} -ErrorAction SilentlyContinue; if($p -and $p.ProcessName -eq 'CoDMP'){ for($i=0;$i -lt 12 -and -not $p.HasExited;$i++){ $p.Refresh(); if(-not $p.HasExited -and $p.MainWindowHandle -ne 0){ [void]$p.CloseMainWindow() }; [void]$p.WaitForExit(1000) } }`);
  if(alive(pid)){how='stopped hard';try{process.kill(pid)}catch{}for(let i=0;i<40&&alive(pid);i++)nap(100)}
  if(alive(pid))return'STILL RUNNING';if(c)runDir(c.inst);forget(pid);return how}
module.exports={alive,games,runDir,makeRoom,register,read,forget,close,list,env,MARK};
