const {build}=require('../tools/nav/grid.js');for(const m of process.argv.slice(2)){const g=build(m),N=g.N;
 // same island filter as the builder
 const lost=g.seeds.filter(s=>s.n<0||!N[s.n].main);const by={};for(const s of g.seeds){const k=s.cls;by[k]??=[0,0];by[k][0]++;if(s.n<0||!N[s.n].main)by[k][1]++}
 console.log(m,'nodes',N.length,'main',g.mainCount,'spawns lost',lost.length,JSON.stringify(by));
 for(const s of lost){if(s.n<0){console.log('  no floor at',s.cls,s.x,s.y,s.z);continue}
  const seen=new Map([[s.n,-1]]),q=[s.n];let hit=-1;for(let h=0;h<q.length&&hit<0;h++)for(const k of N[q[h]].nb)if(k>=0&&!seen.has(k)){seen.set(k,q[h]);q.push(k);if(N[k].main){hit=k;break}}
  const area=q.length,zs=q.map(i=>N[i].z);console.log('  ',s.cls,s.x,s.y,s.z,'floor',N[s.n].z.toFixed(0),'area cells',area,'z',Math.min(...zs).toFixed(0),'to',Math.max(...zs).toFixed(0),'can walk/drop to main:',hit>=0?`yes at ${N[hit].x*16},${N[hit].y*16},${N[hit].z.toFixed(0)}`:'no',
   'x',Math.min(...q.map(i=>N[i].x*16)),Math.max(...q.map(i=>N[i].x*16)),'y',Math.min(...q.map(i=>N[i].y*16)),Math.max(...q.map(i=>N[i].y*16)))}}
