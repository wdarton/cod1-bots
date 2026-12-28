// node testenv/sdlook.js : bomb zones, objects that exist only in Search and Destroy, and which links of the route data they block
const {load}=require('../tools/nav/bsp.js'),fs=require('fs');
for(const f of fs.readdirSync('reference/bsp').filter(f=>/\.bsp$/.test(f))){const map=f.replace('.bsp','');const w=load('reference/bsp/'+f);if(!w.ents.some(e=>e.targetname==='bombzone_A'))continue;
 const nav=fs.readFileSync(`mod/maps/MP/gametypes/_codbots_nav_${map}.gsc`,'latin1');
 const W=[...nav.matchAll(/\bw\(\(([-\d.]+),([-\d.]+),([-\d.]+)\),(\d+)\)/g)].map(m=>m.slice(1,4).map(Number)),L=[...nav.matchAll(/\be\((\d+),(\d+),(\d+),(\d+)\)/g)].map(m=>m.slice(1).map(Number));
 console.log('==',map,'waypoints',W.length,'links',L.length);
 for(const e of w.ents){if(!e.model||e.model[0]!=='*')continue;const m=w.models[+e.model.slice(1)],o=(e.origin||'0 0 0').split(' ').map(Number),bb=[m.min.map((v,k)=>Math.round(v+o[k])),m.max.map((v,k)=>Math.round(v+o[k]))];
  if(/^bombzone_/.test(e.targetname||'')){const inz=W.filter(p=>p[0]>bb[0][0]&&p[0]<bb[1][0]&&p[1]>bb[0][1]&&p[1]<bb[1][1]&&p[2]>bb[0][2]-70&&p[2]<bb[1][2]).length;console.log('  zone',e.targetname,bb.join(' .. '),'size',bb[1].map((v,k)=>v-bb[0][k]).join('x'),'brushes',m.n[5],'waypoints inside',inz)}
  else if(e.classname==='script_brushmodel'&&/^(sd|bombzone)$/.test(e.script_gameobjectname||'')){const B=w.brushes.slice(m.n[4],m.n[4]+m.n[5]);let hit=0;const list=[];
    for(const[a,b]of L){const p=W[a],q=W[b],n=Math.ceil(Math.hypot(p[0]-q[0],p[1]-q[1])/8)||1;let bad=false;for(let i=0;i<=n&&!bad;i++){const c=p.map((v,k)=>v+(q[k]-v)*i/n);for(const s of B){if(!(s.contents&0x810011))continue;const P=s.planes.map(z=>[z[0],z[1],z[2],z[3]+z[0]*o[0]+z[1]*o[1]+z[2]*o[2]]);
       // player box 15 half width, feet at c+18 (step) to c+70
       if(P.every(z=>z[0]*c[0]+z[1]*c[1]+z[2]*(z[2]>0?c[2]+18:c[2]+70)<z[3]+15*(Math.abs(z[0])+Math.abs(z[1])))){bad=true;break}}}if(bad){hit++;list.push(a+'_'+b)}}
    console.log('  object',e.script_gameobjectname,e.targetname||'',e.script_exploder||'',bb.join(' .. '),'solid brushes',B.filter(s=>s.contents&0x810011).length,'of',B.length,'mats',[...new Set(B.map(s=>s.mat))].slice(0,3).join(),'links blocked',hit,list.slice(0,10).join(' '))}
 }}
