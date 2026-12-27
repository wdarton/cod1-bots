const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('tools/nav/grid.js',[
["KP=V.size(4,8),","KI=S.size(10.5,40),K1=S.size(1,40),KP=V.size(4,8),"],
["  // up, across (checked halfway",`  // Feet are round: more than about 10 units over an edge a player slips off, and where the ground right below is too steep it slides down,
  // even if one corner of the player's box would still find something to rest on.
  const holds=new Map(),firm=(cx,cy,z)=>{const id=cx+','+cy+','+Math.round(z);let r=holds.get(id);if(r!==undefined)return r;let a=-1e9,b=-1e9,nz=1;for(const i of S.column(cx*CELL,cy*CELL,KI))if(i[1]<=z+0.1)a=i[1];
    for(const i of S.column(cx*CELL,cy*CELL,K1))if(i[1]<=z+0.1){b=i[1];nz=i[2]}r=a>z-12&&!(b>z-26&&nz<0.7);holds.set(id,r);return r};
  // up, across (checked halfway`],
["if(e.nz<0.7)return null;","if(e.nz<0.7||!firm(n.x+DX[d],n.y+DY[d],e.fl))return null;"],
["FALL=250/* does not hurt yet */","FALL=300/* up to about 250 does not hurt, 300 costs up to a third of the health */"]]);
ed('tools/nav/build.js',[["go(at(N[n].x+DX[d],N[n].y+DY[d],z),40,D)}","go(at(N[n].x+DX[d],N[n].y+DY[d],z),N[n].z-z>250?3000:40,D)}"],
["for(const s of g.seeds){if(s.n<0||N[s.n].main)continue;","for(const s of g.seeds){if(s.n<0){shut.push(s);continue}if(N[s.n].main)continue;"]]);
