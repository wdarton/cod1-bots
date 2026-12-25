process.env.NAVCAP='150000';const {build}=require('../tools/nav/grid.js'),{Img}=require('../tools/nav/png.js');const m=process.argv[2],g=build(m),N=g.N;
const mm=a=>a.reduce((r,v)=>[Math.min(r[0],v),Math.max(r[1],v)],[1e9,-1e9]);
const sx=mm(g.seeds.map(s=>s.x)),sy=mm(g.seeds.map(s=>s.y));console.log(m,'spawn box',sx,sy,'nodes box',mm(N.map(n=>n.x*16)),mm(N.map(n=>n.y*16)),mm(N.map(n=>n.z|0)));
// first nodes (in flood order) that leave the spawn box by 1500
const par=new Int32Array(N.length).fill(-1);N.forEach((n,i)=>n.nb.forEach(k=>{if(k>i&&par[k]<0)par[k]=i}));
const o=N.findIndex(n=>n.x*16<sx[0]-1200||n.x*16>sx[1]+1200||n.y*16<sy[0]-1200||n.y*16>sy[1]+1200);let c=[],i=o;while(i>=0){c.push(i);i=par[i]}
c.reverse();let last=null;console.log('path out',c.length);for(const k of c){const n=N[k];if(!last||Math.abs(n.z-last.z)>=20||k===o||Math.hypot(n.x-last.x,n.y-last.y)>25){console.log('  ',n.x*16,n.y*16,n.z.toFixed(1),n.crouch?'crouch':'');last=n}}
