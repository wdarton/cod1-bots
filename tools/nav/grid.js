// Builds the walkable grid for one map: nodes every 16 units on every floor, and the steps possible between them.
const {load,Solids,triPlanes,MASK}=require('./bsp.js');
const CELL=16,STEP=18,JUMP=33,DROP=120,STAND=71.5,CROUCH=52,DX=[1,1,0,-1,-1,-1,0,1],DY=[0,1,1,1,0,-1,-1,-1];
function build(map){
  const w=load(`reference/bsp/${map}.bsp`),S=new Solids(),V=new Solids(),T=new Solids(); // player collision | sight | hazards
  const box=v=>[[0,1,2].map(k=>Math.min(...v.map(p=>p[k]))),[0,1,2].map(k=>Math.max(...v.map(p=>p[k])))];
  const w0=w.models[0].n,modelOf=(i)=>w.models.findIndex(m=>i>=m.n[4]&&i<m.n[4]+m.n[5]);
  const entOf={};w.ents.forEach(e=>{if(e.model&&e.model[0]==='*')entOf[+e.model.slice(1)]=e});
  w.brushes.forEach((b,i)=>{const m=modelOf(i);let min=b.min,max=b.max,P=b.planes;
    if(m>0){const e=entOf[m];if(!e)return;const o=(e.origin||'0 0 0').split(' ').map(Number);P=P.map(p=>[p[0],p[1],p[2],p[3]+p[0]*o[0]+p[1]*o[1]+p[2]*o[2]]);min=min.map((v,k)=>v+o[k]);max=max.map((v,k)=>v+o[k]);
      if(/^trigger/.test(e.classname)){if(e.targetname==='minefield'||e.classname==='trigger_hurt')T.add(P,min,max,e.classname);return}
      if(e.script_gameobjectname)return;}
    if(b.contents&MASK)S.add(P,min,max,'b');if(b.contents&1)V.add(P,min,max,'b')});
  for(const t of w.tris){const P=triPlanes(t),[a,b]=box(t.v);if(t.contents&MASK)S.add(P,a,b,'t');if(t.contents&1)V.add(P,a,b,'t')}
  const KS=S.size(15,STAND),KC=S.size(15,CROUCH),KF=S.size(4,40),KP=V.size(4,8),KT=T.size(15,STAND);
  const cache=new Map(),col=(x,y,k)=>{const id=(k===KS?'s':k===KC?'c':'f')+x+','+y;let c=cache.get(id);if(!c)cache.set(id,c=S.column(x*CELL/2,y*CELL/2,k));return c}; // x,y in half cells
  // free gap containing height z: {floor, slope, top} or null
  const gap=(x,y,k,z)=>{const c=col(x,y,k);let fl=-1e9,nz=1;for(const i of c){if(i[1]<=z+0.03){fl=i[1];nz=i[2]}else return i[0]>=z-0.03?{fl,nz,top:i[0]}:null}return{fl,nz,top:1e9}};
  const N=[],at=new Map();
  const find=(cx,cy,z)=>{for(const n of at.get(cx+','+cy)||[])if(Math.abs(N[n].z-z)<=4)return n;return-1};
  const add=(cx,cy,z)=>{if(T.column(cx*CELL,cy*CELL,KT).some(i=>z+1>i[0]&&z+1<i[1]))return-1;const g=gap(cx*2,cy*2,KS,z+0.1);
    const n=N.push({x:cx,y:cy,z,crouch:!(g&&g.top>=z&&z-g.fl<1),nb:new Array(8).fill(-1),jump:0,duck:0,wall:4,main:false,full:0,low:0})-1;const k=cx+','+cy;if(at.has(k))at.get(k).push(n);else at.set(k,[n]);return n};
  // The player is a rounded capsule. Move one along in small steps: its feet ride over what is under it, and whatever
  // stands 15 units ahead may be at most "rise" above the feet. Many small stairs pass, one tall ledge does not.
  const at2=(x,y,z)=>{let fl=-1e9;for(const i of S.column(x,y,KF)){if(i[1]<=z+0.03)fl=i[1];else return i[0]>=z-0.03?fl:null}return fl};
  const under=(x,y,ux,uy,z)=>{let f=-1e9;for(let r=-15;r<=15;r+=3){const h=at2(x+ux*r,y+uy*r,z);if(h===null)continue;f=Math.max(f,h-(15-Math.sqrt(225-r*r)))}return f};
  const climbs=(n,d,rise)=>{const len=(d&1)?1.41421:1,ux=DX[d]/len,uy=DY[d]/len,x=n.x*CELL,y=n.y*CELL;let feet=under(x,y,ux,uy,n.z+1);if(feet<n.z-20)feet=n.z-8;
    for(let s=0;s<=CELL*len+0.1;s+=4){const f=under(x+ux*s,y+uy*s,ux,uy,feet+rise+0.5);if(f<feet-60)return false;feet=f;if(at2(x+ux*(s+15),y+uy*(s+15),feet+rise+0.5)===null)return false}return true};
  // up, across (checked halfway and at the far cell), then down
  const step=(n,d,rise,k)=>{const a=gap(n.x*2,n.y*2,k,n.z+0.1);if(!a)return null;const u=Math.min(n.z+rise,a.top-0.05);if(u<n.z)return null;
    const m=gap(n.x*2+DX[d],n.y*2+DY[d],k,u);if(!m)return null;const e=gap(n.x*2+2*DX[d],n.y*2+2*DY[d],k,u);if(!e)return null;if(e.fl<n.z-24)n.cliff=true;if(e.nz<0.7||e.fl<n.z-DROP)return null;
    if(e.fl>n.z-10){const low=(x,y,z)=>{const q=gap(x,y,KF,z+0.5);return q&&q.fl>z-40?q.fl:z},feet=Math.min(low(n.x*2,n.y*2,n.z),low(n.x*2+DX[d],n.y*2+DY[d],Math.max(m.fl,n.z-20)));
      if(e.fl-feet>12&&!climbs(n,d,rise))return null} // the quick look says it goes up a fair bit: walk it properly
    return e.fl};
  const seeds=[];for(const e of w.ents)if(/^mp_.*_spawn(_|$)/.test(e.classname)){const [x,y,z]=e.origin.split(' ').map(Number);let best=-1,bd=1e9;
    for(let cx=Math.round(x/CELL)-1;cx<=Math.round(x/CELL)+1;cx++)for(let cy=Math.round(y/CELL)-1;cy<=Math.round(y/CELL)+1;cy++){let g=null;for(let up=4;up<=28&&!g;up+=8)g=gap(cx*2,cy*2,KS,z+up);if(!g||g.nz<0.7||z-g.fl>220||g.fl>z+10)continue;const dd=(cx*CELL-x)**2+(cy*CELL-y)**2;if(dd<bd){let n=find(cx,cy,g.fl);if(n<0)n=add(cx,cy,g.fl);if(n>=0){best=n;bd=dd}}}
    seeds.push({cls:e.classname,x,y,z,n:best})}
  for(let h=0;h<N.length;h++){const n=N[h];if(N.length>(+process.env.NAVCAP||900000)){if(process.env.NAVCAP)break;throw Error('ran away')}
    for(let d=0;d<8;d++){let z=null,jump=0,duck=0;if(!n.crouch)z=step(n,d,STEP,KS);if(z===null){z=step(n,d,STEP,KC);duck=z!==null}if(z===null&&!n.crouch){z=step(n,d,JUMP,KS);jump=z!==null}if(z===null)continue;
      let m=find(n.x+DX[d],n.y+DY[d],z);if(m<0)m=add(n.x+DX[d],n.y+DY[d],z);if(m<0)continue;n.nb[d]=m;if(jump)n.jump|=1<<d;if(duck)n.duck|=1<<d}}
  // distance (0-4 cells) to the nearest wall or edge
  for(const n of N)for(let d=0;d<8;d++)if(n.nb[d]<0||((n.jump|n.duck)>>d&1)||n.z-N[n.nb[d]].z>24)n.wall=0;
  for(let k=1;k<4;k++)for(const n of N)if(n.wall===k-1)for(const m of n.nb)if(m>=0&&N[m].wall>k)N[m].wall=k;
  // main area: reachable from the spawns, and able to get back
  const rev=N.map(()=>[]);N.forEach((n,i)=>n.nb.forEach(m=>m>=0&&rev[m].push(i)));
  const flood=(s,f)=>{const seen=new Uint8Array(N.length),q=[s];seen[s]=1;for(let h=0;h<q.length;h++)for(const m of f(q[h]))if(m>=0&&!seen[m]){seen[m]=1;q.push(m)}return seen};
  let best=0;for(const s of seeds)if(s.n>=0&&!N[s.n].main&&best<N.length/3){const a=flood(s.n,i=>N[i].nb),b=flood(s.n,i=>rev[i]);let c=0;N.forEach((n,i)=>c+=a[i]&&b[i]);if(c>best){best=c;N.forEach((n,i)=>n.main=!!(a[i]&&b[i]))}}
  // cover: does something solid stand within 48 units, at crouching height and at eye height?
  const solidAt=(x,y,z)=>V.column(x,y,KP).some(i=>z>i[0]&&z<i[1]);
  for(const n of N)if(n.main&&n.wall<3)for(let d=0;d<8;d++){const l=(d&1)?0.7071:1;let lo=false,hi=false;for(let r=16;r<=48&&!(lo&&hi);r+=6){const x=n.x*CELL+DX[d]*r*l,y=n.y*CELL+DY[d]*r*l;lo=lo||solidAt(x,y,n.z+30);hi=hi||solidAt(x,y,n.z+60)}if(lo&&hi)n.full|=1<<d;else if(lo)n.low|=1<<d}
  return{map,w,N,seeds,mainCount:best,S,V,KP,at,CELL,DX,DY};}
module.exports={build,CELL,DX,DY};
