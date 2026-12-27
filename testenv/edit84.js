const fs=require('fs');let f='tools/nav/build.js',s=fs.readFileSync(f,'utf8');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a.slice(0,80));s=s.replace(a,()=>b)};
one("// 3. Drop links that save nothing",`// 2c. Nooks: places from where no waypoint can be walked to in a straight line, such as the gap behind a crate. Spawn points always get one, others if there is some room.
{const ends=n=>{const o=own[n];if(o<0)return false;addWp(n);let ok=true;for(const[a,b]of[[n,W[o].n],[W[o].n,n]]){const r=route(a,b,SPACING*8);if(r)join(r.path);else ok=false}return ok};
 const bk=new Map();let filed=0;const file=()=>{for(;filed<W.length;filed++){const n=N[W[filed].n],k=(n.x>>4)+','+(n.y>>4);if(!bk.has(k))bk.set(k,[]);bk.get(k).push(filed)}};
 const sees=i=>{const n=N[i],c=[];for(let a=-2;a<=2;a++)for(let b=-2;b<=2;b++)for(const j of bk.get(((n.x>>4)+a)+','+((n.y>>4)+b))||[]){const w=N[W[j].n];c.push([Math.hypot(w.x-n.x,w.y-n.y)*CELL+(w.z-n.z)**2*0.05,j])}return c.sort((a,b)=>a[0]-b[0]).slice(0,24).some(([,j])=>straight(i,W[j].n))};
 file();let sp=0,nk=0;for(const q of g.seeds)if(q.n>=0&&N[q.n].main&&!sees(q.n)){if(ends(q.n))sp++;file()}
 const lone=new Set();N.forEach((n,i)=>{if(n.main&&!sees(i))lone.add(i)});const was=lone.size;for(const i of[...lone]){if(!lone.has(i))continue;let q=[i];const c=new Set(q);for(let h=0;h<q.length;h++)for(const m of N[q[h]].nb)if(m>=0&&lone.has(m)&&!c.has(m)){c.add(m);q.push(m)}
  for(let t=0;t<4&&q.length>=8;t++){let b=q[0],bs=-1;for(const m of q.length>60?q.filter((_,k)=>k%Math.ceil(q.length/60)===0):q){const v=q.reduce((v,o)=>v+(straight(o,m)?1:0),0)+N[m].wall;if(v>bs){bs=v;b=m}}ends(b);nk++;q=q.filter(o=>!straight(o,b))}
  c.forEach(m=>lone.delete(m))}
 console.log(map+': '+was+' places without a straight way to a waypoint; '+sp+' spawn points and '+nk+' nooks got their own')}
// 3. Drop links that save nothing`);
fs.writeFileSync(f,s);
