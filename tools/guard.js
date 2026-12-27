// Started by gamewindow.js, one for all tests, and ends by itself. Closes the games of a test that is gone: interrupted, timed
// out or crashed. A window somebody is playing in is left alone, and so is the server it needs.
const fs=require('fs'),path=require('path'),g=require('./gamewindow.js');const pidf=path.join(g.env,'guard.pid');
try{if(g.alive(+fs.readFileSync(pidf,'utf8')))process.exit(0);fs.rmSync(pidf,{force:true})}catch{}
try{fs.writeFileSync(pidf,String(process.pid),{flag:'wx'})}catch{process.exit(0)}
const say=t=>{try{fs.appendFileSync(path.join(g.env,'guard.log'),new Date().toISOString().slice(0,19)+' '+t+'\n')}catch{}};
function look(){let cards=[];try{cards=fs.readdirSync(g.list).filter(f=>/^\d+\.json$/.test(f)).map(f=>g.read(+f.slice(0,-5))).filter(Boolean)}catch{}
  const dead=cards.filter(c=>!g.alive(c.pid));for(const c of dead)g.forget(c.pid);cards=cards.filter(c=>!dead.includes(c)&&c.owner);if(!cards.length){fs.rmSync(pidf,{force:true});process.exit(0)}
  const lost=cards.filter(c=>!g.alive(c.owner));if(lost.length){const real=g.games(),playing=c=>cards.some(w=>w.inst===c.inst&&w.window&&w.by==='player');
    for(const c of lost){const r=real.find(r=>r.pid===c.pid);if(!r||r.inst!==c.inst){g.forget(c.pid);continue} // the number now belongs to something else
      if(playing(c))continue;say(`${c.window?'window':'server'} ${c.pid} of instance ${c.inst}: its test is gone, ${g.close(c.pid)}`)}}
  setTimeout(look,3000)}
look();
