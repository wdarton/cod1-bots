const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'utf8');for(let[a,b,n=1]of L){if(s.split(a).length!==n+1)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.split(a).join(b)}fs.writeFileSync(f,s)}
ed('tools/nav/build.js',[["// ---- output\n",`// 6d. The grid is coarse. Where a waypoint lies close to an edge and there is room on the other side, put it up to 8 units further in.
const moved=new Map();{const S=g.S,KS='15_71.5',KI='10.5_40',floor=(x,y,z)=>{let f=-1e9;for(const i of S.column(x,y,KI))if(i[1]<=z+8)f=Math.max(f,i[1]);return f},fits=(x,y,z)=>!S.column(x,y,KS).some(i=>i[0]<z+60&&i[1]>z+8);
 const keep=new Set();W.forEach((w,i)=>w.to.forEach((e,b)=>{if(e.f){keep.add(i);keep.add(b)}}));LAD.forEach(([a,b])=>{keep.add(a);keep.add(b)});
 W.forEach((w,i)=>{if(keep.has(i))return;const n=N[w.n],x=n.x*CELL,y=n.y*CELL,rate=(a,b)=>{if(!fits(x+a,y+b,n.z)||Math.abs(floor(x+a,y+b,n.z)-n.z)>8)return-1;let s=0;for(let d=0;d<8;d++){const u=d&1?.7071:1;for(const r of[5,10])if(floor(x+a+DX[d]*u*r,y+b+DY[d]*u*r,n.z)>n.z-24)s++}return s};
  const at0=rate(0,0);if(at0<0||at0===16)return;let best=at0,bp=null;for(const r of[4,8])for(let d=0;d<8;d++){const a=DX[d]*r,b=DY[d]*r,s=rate(a,b);if(s>best){best=s;bp=[a,b]}}if(bp)moved.set(w.n,[x+bp[0],y+bp[1]])});
 console.log(map+': '+moved.size+' waypoints moved away from an edge')}
// ---- output
`],["calls.push(`w((${n.x*CELL},${n.y*CELL},${R(n.z)}),${rad(n)});`)","const m=moved.get(w.n)||[n.x*CELL,n.y*CELL];calls.push(`w((${m[0]},${m[1]},${R(n.z)}),${rad(n)});`)"],
["W:W.map((w,i)=>({p:pos(i),","W:W.map((w,i)=>({p:moved.has(w.n)?[...moved.get(w.n),N[w.n].z]:pos(i),"]]);
