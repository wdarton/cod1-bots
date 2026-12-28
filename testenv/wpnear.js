const fs=require('fs');const [m,x,y,z,r]=process.argv.slice(2).map((v,i)=>i?+v:v);const g=fs.readFileSync(__dirname+'/../mod/maps/MP/gametypes/_codbots_nav_mp_'+m+'.gsc','latin1');
const W=[...g.matchAll(/\bw\(\(([-\d.]+),([-\d.]+),([-\d.]+)\),(\d+)\)/g)].map(x=>x.slice(1).map(Number)),L=[...g.matchAll(/\be\((\d+),(\d+),(\d+),(\d+)\)/g)].map(x=>x.slice(1).map(Number));
const inc=W.map(()=>[]),out=W.map(()=>[]);for(const[a,b,c,f]of L){out[a].push(b+(f?'f'+f:'')+'c'+c);inc[b].push(a+(f?'f'+f:'')+'c'+c)}
console.log(m,W.length,'one-way from',(/\bb\((\d+)\)/.exec(g)||[])[1],'perches',(g.match(/\bx\(\([^;]*;/g)||[]).join(' '));
W.forEach((w,i)=>{const d=Math.hypot(w[0]-x,w[1]-y);if(d<(r||300)&&Math.abs(w[2]-z)<140)console.log(i,w.join(),'d',d|0,'out',out[i].join(' '),'| in',inc[i].join(' '))});
