// node tools/nav/foliage.js <map...> : what eyes should not see through although bullets pass.
// The maps mark this for the game's own AI ("nosight"). Each marked block is fitted with an ellipsoid or a turned box,
// which a script can test cheaply, and the fit is checked against the real shape.
// Writes mod/maps/MP/gametypes/_codbots_foliage_<map>.gsc
const fs=require('fs'),{load}=require('./bsp.js');
const inside=(P,p)=>{for(const q of P)if(q[0]*p[0]+q[1]*p[1]+q[2]*p[2]>q[3]+0.01)return false;return true};
let seed=1;const rnd=()=>(seed=(seed*1103515245+12345)&0x7fffffff)/0x7fffffff;
// corner points of a convex block, from triples of its planes
function corners(P){const V=[];for(let i=0;i<P.length;i++)for(let j=i+1;j<P.length;j++)for(let k=j+1;k<P.length;k++){const a=P[i],b=P[j],c=P[k],cr=(u,v)=>[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]],bc=cr(b,c),det=a[0]*bc[0]+a[1]*bc[1]+a[2]*bc[2];if(Math.abs(det)<1e-5)continue;const ca=cr(c,a),ab=cr(a,b),p=[0,1,2].map(n=>(a[3]*bc[n]+b[3]*ca[n]+c[3]*ab[n])/det);if(inside(P.map(q=>[q[0],q[1],q[2],q[3]+0.1]),p))V.push(p)}return V}
function fit(V,test){ // V: corner points, test(p): inside the real shape?
  const z0=Math.min(...V.map(p=>p[2])),z1=Math.max(...V.map(p=>p[2]));let best=null;
  for(let deg=0;deg<90;deg+=3){const c=Math.cos(deg*Math.PI/180),s=Math.sin(deg*Math.PI/180),X=V.map(p=>p[0]*c+p[1]*s),Y=V.map(p=>-p[0]*s+p[1]*c),x0=Math.min(...X),x1=Math.max(...X),y0=Math.min(...Y),y1=Math.max(...Y),A=(x1-x0)*(y1-y0);if(!best||A<best.A-1)best={A,c,s,m:[(x0+x1)/2,(y0+y1)/2],h:[(x1-x0)/2,(y1-y0)/2,(z1-z0)/2]}}
  const o={cx:best.m[0]*best.c-best.m[1]*best.s,cy:best.m[0]*best.s+best.m[1]*best.c,cz:(z0+z1)/2,c:best.c,s:best.s,h:best.h};
  let a=0,box=0,ell=0,ab=0,ae=0;const N=1500;for(let i=0;i<N;i++){const u=[0,1,2].map(()=>rnd()*2.2-1.1),p=[o.cx+(u[0]*o.h[0])*o.c-(u[1]*o.h[1])*o.s,o.cy+(u[0]*o.h[0])*o.s+(u[1]*o.h[1])*o.c,o.cz+u[2]*o.h[2]],r=test(p),b=u.every(v=>Math.abs(v)<=1),e=u[0]**2+u[1]**2+u[2]**2<=1.15;a+=r;box+=b;ell+=e;ab+=r&&b;ae+=r&&e}
  o.lean=0;
  o.iouB=ab/(a+box-ab||1);o.iouE=ae/(a+ell-ae||1);o.type=o.iouE>o.iouB?1:2;o.iou=Math.max(o.iouE,o.iouB);
  // firs and pines: round, wide at the bottom, narrow at the top. lean holds how wide the top is, as a share of the bottom
  if(o.iou<0.8){let bt=null;for(let k=0;k<=0.91;k+=0.1){let A=0,B=0,I=0;for(let i=0;i<1200;i++){const u=[0,1,2].map(()=>rnd()*2.2-1.1),p=[o.cx+(u[0]*o.h[0])*o.c-(u[1]*o.h[1])*o.s,o.cy+(u[0]*o.h[0])*o.s+(u[1]*o.h[1])*o.c,o.cz+u[2]*o.h[2]],t=test(p),b=Math.abs(u[2])<=1&&Math.hypot(u[0],u[1])<=(1+k)/2-(1-k)/2*u[2];A+=t;B+=b;I+=t&&b}const q=I/(A+B-I||1);if(!bt||q>bt.q)bt={q,k}}if(bt.q>o.iou+0.05)return{...o,lean:bt.k,type:3,iou:bt.q}}
  if(o.iou<0.75){let bl=null;for(let deg=0;deg<180;deg+=3){const c=Math.cos(deg*Math.PI/180),s=Math.sin(deg*Math.PI/180);for(let k=-0.6;k<=0.61;k+=0.04){const X=V.map(p=>p[0]*c+p[1]*s-k*(p[2]-(z0+z1)/2)),Y=V.map(p=>-p[0]*s+p[1]*c),x0=Math.min(...X),x1=Math.max(...X),y0=Math.min(...Y),y1=Math.max(...Y),A=(x1-x0)*(y1-y0);if(!bl||A<bl.A-1)bl={A,c,s,k,m:[(x0+x1)/2,(y0+y1)/2],h:[(x1-x0)/2,(y1-y0)/2,(z1-z0)/2]}}}
    const q={cx:bl.m[0]*bl.c-bl.m[1]*bl.s,cy:bl.m[0]*bl.s+bl.m[1]*bl.c,cz:(z0+z1)/2,c:bl.c,s:bl.s,h:bl.h,lean:bl.k,type:2};let A=0,B=0,I=0;for(let i=0;i<1500;i++){const u=[0,1,2].map(()=>rnd()*2.2-1.1),lx=u[0]*q.h[0]+q.lean*u[2]*q.h[2],p=[q.cx+lx*q.c-u[1]*q.h[1]*q.s,q.cy+lx*q.s+u[1]*q.h[1]*q.c,q.cz+u[2]*q.h[2]],t=test(p),b=u.every(v=>Math.abs(v)<=1);A+=t;B+=b;I+=t&&b}
    q.iou=I/(A+B-I||1);if(q.iou>o.iou+0.05)return q}
  return o}
module.exports={corners,fit,inside};
if(require.main===module)for(const map of process.argv.slice(2)){const w=load(`reference/bsp/${map}.bsp`),mdl=w.ents.filter(e=>e.classname==='misc_model').map(e=>({m:e.model.replace('xmodel/',''),o:e.origin.split(' ').map(Number)})),out=[],stat={};
  const near=(x,y,r,re)=>mdl.some(e=>re.test(e.m)&&Math.hypot(e.o[0]-x,e.o[1]-y)<r);
  const add=(o,dense,kind)=>{if(o.h[2]*2<24||Math.max(o.h[0],o.h[1])*2<16)return;out.push({...o,dense,kind});(stat[kind]??=[]).push(o.iou)};
  for(const b of w.brushes){const mat=b.mat.split('/').pop();let kind=null;
    if(mat==='nosight_noclip'||mat==='clip_nosight_nothing')kind='core';else if(mat==='clipfoliage')kind='leaves';else continue;
    const o=fit(corners(b.planes),p=>inside(b.planes,p));
    if(mat==='clip_nosight_nothing'&&!near(o.cx,o.cy,90,/shrub|hedgrow|bush/i))continue; // also used for furniture
    if(near(o.cx,o.cy,40,/grasstuft/i)&&!near(o.cx,o.cy,90,/shrub|hedgrow|tree/i))continue; // grass is too low and thin
    if(kind==='leaves'&&near(o.cx,o.cy,60,/hedgrow/i))kind='hedge';        // hedgerows are solid green walls, bushes and treetops are looser at the edge
    add(o,kind!=='leaves',kind)}
  // foliage drawn as surfaces (camouflage nets are left out: people under and behind them are plain to see), not blocks: group touching triangles, treat as thin panels
  const T=w.tris.filter(t=>((t.contents>>>0)===0x20000002)&&!(t.contents&1)),key=p=>p.map(v=>Math.round(v)).join(),grp=new Map(),root=i=>{while(par[i]!==i)i=par[i]=par[par[i]];return i},par=T.map((_,i)=>i),at=new Map();
  T.forEach((t,i)=>t.v.forEach(p=>{const k=key(p);if(at.has(k))par[root(i)]=root(at.get(k));else at.set(k,i)}));T.forEach((t,i)=>{const r=root(i);if(!grp.has(r))grp.set(r,[]);grp.get(r).push(t)});
  let panels=0;const flat=[];for(const g of grp.values()){const N=t=>{const[a,b,c]=t.v,u=b.map((v,i)=>v-a[i]),v=c.map((q,i)=>q-a[i]),n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]],l=Math.hypot(...n)||1;return n.map(x=>x/l)},used=new Set();for(let i=0;i<g.length;i++){if(used.has(i))continue;let V=[...g[i].v];const a=N(g[i]);for(let j=i+1;j<g.length;j++){if(used.has(j))continue;const sh=g[j].v.filter(p=>g[i].v.some(q=>key(p)===key(q))).length,b=N(g[j]);if(sh>=2&&Math.abs(a[0]*b[0]+a[1]*b[1]+a[2]*b[2])>0.97){used.add(j);V.push(...g[j].v);break}}flat.push({v:V})}}
  for(const t of flat){ // one thin box per triangle pair would do, but triangles are few: fit each, a little thick
    const V=[];for(const p of t.v)for(const d of [-3,3])V.push([p[0]+d,p[1]+d,p[2]]),V.push([p[0]-d,p[1]+d,p[2]+d]);const o=fit(V,()=>true);o.type=2;o.iou=1;panels++;out.push({...o,dense:true,kind:'panel'});(stat.panel??=[]).push(1)}
  const R=Math.round,F=v=>+v.toFixed(3),lines=out.map(o=>`f((${R(o.cx)},${R(o.cy)},${R(o.cz)}),(${o.h.map(v=>R(v)||1).join()}),(${F(o.c)},${F(o.s)},${F(o.lean||0)}),${o.type},${o.dense?1:0});`),parts=Math.ceil(lines.length/200);
  const g=[`// Generated by tools/nav/foliage.js from ${map}.bsp. Do not edit.`,'// f = something eyes do not see through: centre, half size, direction and lean, shape (1 rounded, 2 box, 3 like a fir, lean is then the width of its top), dense (1) or loose leaves (0).','main()','{',...[...Array(parts)].map((_,i)=>`\tpart${i}(); wait 0.05;`),'}'];
  for(let i=0;i<parts;i++){g.push(`part${i}()`,'{');const s=lines.slice(i*200,i*200+200);for(let j=0;j<s.length;j+=3)g.push('\t'+s.slice(j,j+3).join(' '));g.push('}')}
  g.push('f(c, h, d, t, k) { maps\\mp\\gametypes\\_codbots_sight::addFoliage(c, h, d, t, k); }');fs.writeFileSync(`mod/maps/MP/gametypes/_codbots_foliage_${map}.gsc`,g.join('\n')+'\n');
  fs.writeFileSync(`testenv/${map}_foliage.json`,JSON.stringify(out));console.log(map+':',out.length,'shapes;',Object.entries(stat).map(([k,v])=>`${k} ${v.length} (overlap with the real shape: median ${(v.sort((a,b)=>a-b)[v.length>>1]*100).toFixed(0)} %, worst tenth ${(v[Math.floor(v.length*.1)]*100).toFixed(0)} %)`).join(', '))}
