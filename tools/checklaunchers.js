// Runs every launcher in validate/ unattended (game windows open and close by themselves) and prints the outcome.
const {spawnSync}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..'),dir=path.join(root,'validate');
for(const f of fs.readdirSync(dir).filter(f=>f.endsWith('.cmd')).sort((a,b)=>/^5/.test(b)-/^5/.test(a))){const t=Date.now();
  const r=spawnSync('cmd.exe',['/d','/s','/c','""'+path.join(dir,f)+'""'],{env:{...process.env,VALIDATE_SMOKE:'1',SMOKE_PICK:'1'},encoding:'utf8',input:'',timeout:600000,windowsVerbatimArguments:true});
  const o=r.stdout||'';let err='?';try{err=(fs.readFileSync(path.join(root,'testenv/20/codbots/console_mp.log'),'latin1').match(/script runtime error \*/g)||[]).length}catch{}
  console.log(`== ${f} (${Math.round((Date.now()-t)/1000)} s, script errors ${err})\n`+(o.split('\n').filter(l=>/FAIL|RESULT|STOPPED|STUCK|INFO|PASS  (same|not_a|input)|slot \d/.test(l)).join('\n')||'  finished normally')+(r.stderr?'\n'+r.stderr:''))}
