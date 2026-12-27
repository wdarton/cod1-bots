// Reads collision from a CoD 1 (IBSP v59) map and answers "at which heights is a box blocked at this x,y?"
// Every solid is convex, so for a fixed column that answer is one height interval per solid.
const fs=require('fs');
const MASK=0x810011; // the game's own player collision mask, without other players
function load(file){
  const b=fs.readFileSync(file),L=i=>({len:b.readUInt32LE(8+i*8),ofs:b.readUInt32LE(12+i*8)});
  if(b.toString('latin1',0,4)!=='IBSP'||b.readInt32LE(4)!==59)throw Error('not a CoD 1 map');
  const mats=[],m=L(0);for(let o=m.ofs;o<m.ofs+m.len;o+=72)mats.push({name:b.toString('latin1',o,o+64).replace(/\0.*$/s,''),contents:b.readUInt32LE(o+68),surface:b.readUInt32LE(o+64)});
  const pl=L(2),plane=i=>[0,4,8,12].map(k=>b.readFloatLE(pl.ofs+i*16+k));
  const brushes=[],br=L(4),bs=L(3);let side=bs.ofs;
  for(let o=br.ofs;o<br.ofs+br.len;o+=4){const n=b.readUInt16LE(o),mat=b.readUInt16LE(o+2),P=[];
    const ax=[0,1,2,3,4,5].map(k=>b.readFloatLE(side+k*8));   // xmin xmax ymin ymax zmin zmax
    P.push([-1,0,0,-ax[0]],[1,0,0,ax[1]],[0,-1,0,-ax[2]],[0,1,0,ax[3]],[0,0,-1,-ax[4]],[0,0,1,ax[5]]);
    for(let k=6;k<n;k++)P.push(plane(b.readUInt32LE(side+k*8)));
    side+=n*8;brushes.push({planes:P,contents:mats[mat].contents,mat:mats[mat].name,ladder:!!(mats[mat].surface&8),min:[ax[0],ax[2],ax[4]],max:[ax[1],ax[3],ax[5]]});}
  if(side!==bs.ofs+bs.len)throw Error('brush sides do not add up');
  const cv=L(25),vert=i=>[0,4,8].map(k=>b.readFloatLE(cv.ofs+i*12+k)),ci=L(26),pc=L(24),tris=[];let patches=0,terrains=0;
  for(let o=pc.ofs;o<pc.ofs+pc.len;o+=16){const mat=b.readUInt16LE(o),type=b.readUInt16LE(o+2),A=b.readUInt16LE(o+4),B=b.readUInt16LE(o+6),x=b.readUInt32LE(o+8),y=b.readUInt32LE(o+12),c=mats[mat].contents;
    if(type===0){patches++;const w=A,h=B,cp=[];for(let i=0;i<w*h;i++)cp.push(vert(y+i)); // curved patch: 3x3 pieces
      for(let r=0;r+2<h;r+=2)for(let q=0;q+2<w;q+=2){const N=4,g=[],B2=t=>[(1-t)*(1-t),2*t*(1-t),t*t];
        for(let i=0;i<=N;i++)for(let j=0;j<=N;j++){const u=B2(j/N),v=B2(i/N),p=[0,0,0];for(let a=0;a<3;a++)for(let d=0;d<3;d++)for(let k=0;k<3;k++)p[k]+=v[a]*u[d]*cp[(r+a)*w+q+d][k];g.push(p)}
        for(let i=0;i<N;i++)for(let j=0;j<N;j++){const a=i*(N+1)+j;tris.push({v:[g[a],g[a+1],g[a+N+1]],contents:c},{v:[g[a+1],g[a+N+2],g[a+N+1]],contents:c})}}}
    else{terrains++;for(let i=0;i+2<B;i+=3)tris.push({v:[0,1,2].map(k=>vert(x+b.readUInt16LE(ci.ofs+(y+i+k)*2))),contents:c})}}
  const models=[],mo=L(27);for(let o=mo.ofs;o<mo.ofs+mo.len;o+=48)models.push({min:[0,4,8].map(k=>b.readFloatLE(o+k)),max:[12,16,20].map(k=>b.readFloatLE(o+k)),n:[24,28,32,36,40,44].map(k=>b.readUInt32LE(o+k))});
  const en=L(29),ents=[];for(const m of b.toString('latin1',en.ofs,en.ofs+en.len).matchAll(/\{([^}]*)\}/g)){const e={};for(const k of m[1].matchAll(/"([^"]*)"\s+"([^"]*)"/g))e[k[1].toLowerCase()]=k[2];ents.push(e)}
  return{mats,brushes,tris,models,ents,patches,terrains};}
const sub=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]],cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
// Half-spaces "n.p < d" that together describe where a box (half width w, height h, origin at its base) overlaps a solid.
function expand(planes,w,h){return planes.map(([x,y,z,d])=>[x,y,z,d+w*(Math.abs(x)+Math.abs(y))-Math.min(0,z*h)])}
function triPlanes(t){const[a,b,c]=t.v,e=[sub(b,a),sub(c,b),sub(a,c)],ax=[[1,0,0],[0,1,0],[0,0,1],cross(e[0],e[1])];for(const q of e)for(const u of[[1,0,0],[0,1,0],[0,0,1]])ax.push(cross(q,u));
  const P=[];for(const n of ax){const l=Math.hypot(...n);if(l<1e-3)continue;const u=n.map(v=>v/l),p=t.v.map(v=>dot(v,u)),mx=Math.max(...p),mn=Math.min(...p);P.push([...u,mx+0.01],[-u[0],-u[1],-u[2],-mn+0.01])}return P}
class Solids{
  constructor(cell=64){this.c=cell;this.g=new Map();this.items=[]}
  add(planes,min,max,tag){const id=this.items.push({planes,tag,min,max})-1,c=this.c;for(let x=Math.floor((min[0]-16)/c);x<=Math.floor((max[0]+16)/c);x++)for(let y=Math.floor((min[1]-16)/c);y<=Math.floor((max[1]+16)/c);y++){const k=x*100003+y;let a=this.g.get(k);if(!a)this.g.set(k,a=[]);a.push(id)}}
  size(w,h){for(const i of this.items){const e=expand(i.planes,w,h);i[w+'_'+h]=Float64Array.from(e.flat())}return w+'_'+h}
  // blocked height intervals at x,y: [lo, hi, slope of the top surface, tag], merged and sorted
  column(x,y,key){const a=this.g.get(Math.floor(x/this.c)*100003+Math.floor(y/this.c));if(!a)return[];const out=[];
    next:for(const id of a){const it=this.items[id];if(x<it.min[0]-16||x>it.max[0]+16||y<it.min[1]-16||y>it.max[1]+16)continue;const p=it[key];let lo=-1e9,hi=1e9,nz=1;
      for(let i=0;i<p.length;i+=4){const r=p[i+3]-p[i]*x-p[i+1]*y,z=p[i+2];if(z>1e-6){const v=r/z;if(v<hi){hi=v;nz=z}}else if(z<-1e-6){const v=r/z;if(v>lo)lo=v}else if(r<=0)continue next}
      if(hi-lo>1e-3)out.push([lo,hi,nz,it.tag])}
    out.sort((p,q)=>p[0]-q[0]);const m=[];for(const i of out){const l=m[m.length-1];if(l&&i[0]<=l[1]+0.05){if(i[1]>l[1]+0.02||(Math.abs(i[1]-l[1])<=0.02&&i[2]>l[2])){l[1]=Math.max(l[1],i[1]);l[2]=i[2]}}else m.push(i.slice())}return m}
}
module.exports={load,Solids,triPlanes,MASK};
if(require.main===module)for(const m of process.argv.slice(2)){const w=load(`reference/bsp/${m}.bsp`),c={};for(const e of w.ents)c[e.classname]=(c[e.classname]||0)+1;
  console.log(m,'brushes',w.brushes.length,'tris',w.tris.length,'patches',w.patches,'terrain',w.terrains,'models',w.models.length,'model0',JSON.stringify(w.models[0]),'model1',JSON.stringify(w.models[1]));
  console.log(JSON.stringify(c));const s={};for(const b of w.brushes)s[b.contents.toString(16)]=(s[b.contents.toString(16)]||0)+1;console.log('contents',JSON.stringify(s));
  console.log(w.ents.filter(e=>e.model&&e.model[0]==='*').map(e=>`${e.classname}/${e.targetname||''}/${e.script_gameobjectname||''}${e.origin?'@'+e.origin:''}`).join(' | ').slice(0,900));
  console.log('misc_model sample',w.ents.filter(e=>/misc_model|script_model/.test(e.classname)).slice(0,3).map(e=>JSON.stringify(e)).join('\n'))}
