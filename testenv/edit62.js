const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'utf8');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s)}
ed('tools/nav/bsp.js',[["contents:b.readUInt32LE(o+68)});","contents:b.readUInt32LE(o+68),surface:b.readUInt32LE(o+64)});"],["mat:mats[mat].name,min:","mat:mats[mat].name,ladder:!!(mats[mat].surface&8),min:"]]);
let s=fs.readFileSync('tools/nav/grid.js','utf8');const a="  for(let h=0;h<N.length;h++){const n=N[h];if(N.length>";if(s.split(a).length!==2)throw 1;s=s.replace(a,()=>"  let h=0;const spread=()=>{for(;h<N.length;h++){const n=N[h];if(N.length>");
const b="if(m<0)m=add(n.x+DX[d],n.y+DY[d],z);if(m<0)continue;n.nb[d]=m;if(jump)n.jump|=1<<d;if(duck)n.duck|=1<<d}}\n";if(s.split(b).length!==2)throw 2;
s=s.replace(b,()=>b.trimEnd()+`};spread();
  // Ladders. One stands in front, climbs until the floor behind the ladder is reached, and steps over. Upper floors that
  // only ladders lead to are found this way, so go round until nothing new turns up.
  const ladders=[],brs=w.brushes.filter(b=>b.ladder&&b.max[2]-b.min[2]>40),low=(x,y,z0,z1)=>{let r=-1;for(const n of at.get(x+','+y)||[])if(N[n].z>=z0&&N[n].z<=z1&&!N[n].crouch&&(r<0||N[n].z>N[r].z))r=n;return r};
  for(let round=0,had=-1;round<6&&had!==ladders.length;round++){had=ladders.length;
    for(const b of brs)for(const side of[-1,1]){if(ladders.some(l=>l.b===b&&l.side===side))continue;const t=b.max[0]-b.min[0]<b.max[1]-b.min[1]?0:1,c=[(b.min[0]+b.max[0])/2,(b.min[1]+b.max[1])/2],half=(b.max[t]-b.min[t])/2,off=k=>t===0?[c[0]+side*k,c[1]]:[c[0],c[1]+side*k];
      const F=off(half+15.6),fx=Math.round(F[0]/CELL),fy=Math.round(F[1]/CELL);let foot=-1,fd=1e9;
      for(let i=-1;i<=1;i++)for(let j=-1;j<=1;j++){const n=low(fx+i,fy+j,b.min[2]-34,b.min[2]+30);if(n<0)continue;const o=[(fx+i)*CELL-F[0],(fy+j)*CELL-F[1]];if((t===0?o[0]:o[1])*side<-9)continue;const q=Math.hypot(...o);if(q<fd){fd=q;foot=n}}
      if(foot<0)continue;const free=(p,z)=>{const c=S.column(p[0],p[1],KS);let top=1e9;for(const i of c){if(i[1]<=z+0.5)continue;if(i[0]<=z+0.5)return -1;top=Math.min(top,i[0])}return top};
      if(free(F,N[foot].z+19)<b.max[2]-6)continue; // no room to climb on this side
      // the floor one steps onto: straight over the ladder
      let top=-1,land=null;for(let k=16;k<=44&&top<0;k+=4){const p=off(-(half+k)),cx=Math.round(p[0]/CELL),cy=Math.round(p[1]/CELL);if((t===0?(cx*CELL-c[0]):(cy*CELL-c[1]))*-side<half+14)continue;const g=S.column(cx*CELL,cy*CELL,KS);let fl=null;for(const i of g)if(i[1]>=b.max[2]-80&&i[1]<=b.max[2]+18&&i[2]>=0.7)fl=i[1];if(fl===null||fl<N[foot].z+40)continue;
        if(free(F,fl+2)<fl+STAND||free([(F[0]+cx*CELL)/2,(F[1]+cy*CELL)/2],fl+19)<fl+STAND)continue;top=find(cx,cy,fl);if(top<0)top=add(cx,cy,fl);land=[cx*CELL,cy*CELL]}
      if(top<0)continue;ladders.push({b,side,foot,top,F:F.map(Math.round),yaw:t===0?(side>0?180:0):(side>0?270:90),z0:N[foot].z,z1:N[top].z});(N[foot].lad??=[]).push(top);(N[top].lad??=[]).push(foot)}
    spread()}
`);
s=s.replace("n.nb.forEach(m=>m>=0&&rev[m].push(i)));","{n.nb.forEach(m=>m>=0&&rev[m].push(i));for(const m of n.lad||[])rev[m].push(i)});");
s=s.replace("const a=flood(s.n,i=>N[i].nb),","const a=flood(s.n,i=>N[i].lad?[...N[i].nb,...N[i].lad]:N[i].nb),");
s=s.replace("return{map,w,N,","return{map,w,ladders,ladderBlocks:brs.length,N,");fs.writeFileSync('tools/nav/grid.js',s);
