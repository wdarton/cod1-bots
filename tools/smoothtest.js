// node tools/smoothtest.js [seconds] [bots] [map...] : how smoothly do bots run? HUMAN=1 adds a real game client as the yardstick.
// COURSE=1: fixed routes without fighting, the same in every run. BASE=folder tests another copy of the mod. TAG names the logs.
const {spawn,spawnSync}=require('child_process'),fs=require('fs'),path=require('path');const root=path.resolve(__dirname,'..');const [sec='60',bots='8',...m]=process.argv.slice(2),maps=m.length?m:['mp_carentan','mp_brecourt','mp_pavlov'];
const run=(args,env)=>new Promise(r=>{let o='';const p=spawn(process.execPath,[path.join(__dirname,'server.js'),...args],{env:{...process.env,...env}});p.stdout.on('data',d=>o+=d);p.on('close',()=>r(o.trim()))});
const wrap=a=>{while(a>180)a-=360;while(a<-180)a+=360;return a};
function read(file){const by={};let from=0;for(const l of fs.readFileSync(file,'latin1').split('\n')){const i=l.indexOf('SM;');if(i<0)continue;const f=l.slice(i+3).trim().split(';');if(f[0]==='measure')from=+f[1];if(f.length<11)continue;const [t,n,x,y,z,yaw]=f.map(Number),[bits,go,side]=f[6].split(' ').map(Number),ax=v=>[0,127,-127,0][v&3],fw=go??ax(bits>>16),rt=side??ax(bits>>18);const q={t,x,y,z,yaw,bits,fw,rt,pace:Math.max(Math.abs(fw),Math.abs(rt))/127,nav:f[7],mode:f[8],vis:f[9],at:f[10],stance:f[11]},w=by[n]??=[];if(w.length&&w[w.length-1].t===t)w[w.length-1]=q;else w.push(q)}for(const n in by)by[n]=by[n].filter(q=>q.t>from);return by}
// Only stretches of running count: on the way somewhere, nobody in sight.
function measure(T,person){
  const s={frames:0,turns:0,keys:0,taps:0,slow:0,rev:0,hard:0,jerk:0,crab:0,wob:0,moving:0,stops:0};let gapAt=0;
  for(let i=3;i<T.length;i++){const a=T[i-2],b=T[i-1],c=T[i];if(c.t-b.t!==50||b.t-a.t!==50)continue;
    const run=person?Math.hypot(c.x-b.x,c.y-b.y)>2:(c.nav==='moving'&&b.nav==='moving'&&c.vis[0]==='0');if(!run)continue;
    s.frames++;const v=Math.hypot(c.x-b.x,c.y-b.y)*20,v0=Math.hypot(b.x-a.x,b.y-a.y)*20;if(v>300)continue;
    const d1=wrap(b.yaw-a.yaw),d2=wrap(c.yaw-b.yaw);s.jerk+=Math.abs(d2-d1);if(Math.abs(d2)>=23)s.hard++;if(d1*d2<0&&Math.min(Math.abs(d1),Math.abs(d2))>.7)s.rev++;
    if(Math.abs(c.pace-b.pace)>.3)s.keys++;if(b.pace&&!c.pace)s.taps++;
    if(v<120)s.slow++;s.wob+=Math.abs(v-v0);
    if(v>60&&v0>60){const h=wrap((Math.atan2(c.y-b.y,c.x-b.x)-Math.atan2(b.y-a.y,b.x-a.x))*57.2958);s.turns+=Math.abs(h);if(Math.abs(wrap(Math.atan2(c.y-b.y,c.x-b.x)*57.2958-c.yaw))>30)s.crab++}
  }return s}
// a copy of the mod in which every bot reports after each think
function recording(base){const d='testenv/smooth_mod_'+(process.env.TAG||'now');const t=path.join(root,d);fs.rmSync(t,{recursive:true,force:true});fs.cpSync(path.join(root,base),t,{recursive:true});const f=path.join(t,'maps/MP/gametypes/_codbots.gsc');let s=fs.readFileSync(f,'latin1');const n=s.replace(/(self maps\\mp\\gametypes\\_codbots_fight::reset\(\);\r?\n\tfor\(;;\)\r?\n\t\{\r?\n)(\t\twait 0\.05;)/,'$1\t\tself maps\\mp\\gametypes\\_codbots_smooth::note();\n$2');if(n===s)throw 'think loop not found';fs.writeFileSync(f,n,'latin1');return d}
const show=(name,l)=>{const s={};for(const x of l)for(const k in x)s[k]=(s[k]||0)+x[k];const S=s.frames/20,p=x=>(100*x/s.frames).toFixed(1)+'%';return `${name.padEnd(13)} running ${S.toFixed(0)}s | sudden changes of pace ${(s.keys/S).toFixed(2)}/s, stopped pushing ${(s.taps/S).toFixed(2)}/s | below running speed ${p(s.slow)}, speed change ${(s.wob/s.frames).toFixed(1)} per step | view: full-speed turns ${p(s.hard)}, back-and-forth ${(s.rev/S).toFixed(2)}/s, unevenness ${(s.jerk/s.frames).toFixed(2)} deg | path bends ${(s.turns/S).toFixed(0)} deg/s, running sideways ${p(s.crab)}`};
module.exports={routes:file=>Object.fromEntries([...fs.readFileSync(file,'latin1').matchAll(/SR;(\d+);(\S+?);(\w+);(\d+)/g)].map(x=>[x[1]+' '+x[2],x[3]==='arrived'?+x[4]:null])),read,measure,show,wrap};
const MODDIR=require.main===module?recording(process.env.BASE||'mod'):'';
if(require.main===module)Promise.all(maps.map(async(map,i)=>{await new Promise(r=>setTimeout(r,i*1500));const inst=String(+(process.env.FIRST||100)+i),home=path.join(root,'testenv',inst),human=process.env.HUMAN&&i===0,env={INST:inst,MOD:MODDIR+',tests/watch,tests/smooth'};
  await run(['start','+set','g_gametype','tdm','+set','scr_awe_mortar','0','+set','developer','1',...(process.env.COURSE?['+set','smooth_course','1','+set','codbots_navlog','1']:['+set','codbots_count',bots]),'+set','smooth_seconds',sec,'+set','smooth_human',human?'1':'0',...(process.env.ARGS||'').split(' ').filter(Boolean),'+map',map],env);
  let c=0;if(human){await run(['wait','InitGame','20'],env);fs.copyFileSync(path.join(root,'tests/smooth/autoplay.cfg'),path.join(home,'base','codbots','autoplay.cfg'));c=+(await run(['client'],{...env,CLIENT_ARGS:'+exec autoplay.cfg'}))}
  const r=await run(['wait','SM;end|script (compile|runtime) error|ERROR:',String(+sec+50)],env);if(c)spawnSync('powershell',['-NoProfile','-Command',`$p=Get-Process -Id ${c} -ErrorAction SilentlyContinue; if($p){[void]$p.CloseMainWindow(); if(-not $p.WaitForExit(6000)){ $p.Kill() }}`]);await run(['stop'],env);
  const f=path.join(home,'codbots','games_mp.log');fs.copyFileSync(f,path.join(root,'testenv',`smooth_${process.env.TAG||'now'}_${map}.log`));const by=read(f),b=[],h=[];for(const n in by){const isBot=by[n].some(x=>x.nav!=='-');(isBot?b:h).push(measure(by[n],!isBot))}
  const g=fs.readFileSync(f,'latin1'),R=[...g.matchAll(/SR;(\d+);(\S+?);(\w+);(\d+)/g)];const extra=process.env.COURSE?`\n              routes finished ${R.filter(x=>x[3]==='arrived').length}, not ${R.filter(x=>x[3]!=='arrived').length}, snags ${(g.match(/NAV;stuck/g)||[]).length}, slips ${(g.match(/NAV;slip/g)||[]).length}`:'';
  return (r==='matched'?'':r+' ')+show(map,b)+extra+(h.length?'\n'+show('  a person',h):'')+((fs.readFileSync(path.join(home,'codbots','console_mp.log'),'latin1').match(/\*+ script [\s\S]*?\*{10,}\r?\n[\s\S]{0,300}/)||[''])[0]);
})).then(r=>console.log(r.join('\n')));
