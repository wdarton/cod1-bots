const path=require('path');process.chdir(path.resolve(__dirname,'..'));const {build,CELL}=require('../tools/nav/grid.js');const g=build(process.argv[2]),N=g.N;
const comp=new Int32Array(N.length).fill(-1),size=[];const level=(a,d)=>{const m=N[a].nb[d];return m>=0&&N[m].main&&!((N[a].jump>>d)&1)&&N[a].z-N[m].z<=24&&N[m].nb.includes(a)?m:-1};
for(let i=0;i<N.length;i++)if(N[i].main&&comp[i]<0){const q=[i];comp[i]=size.length;for(let h=0;h<q.length;h++)for(let d=0;d<8;d++){const m=level(q[h],d);if(m>=0&&comp[m]<0){comp[m]=size.length;q.push(m)}}size.push(q.length)}
const at=(x,y,z)=>{let b=-1,bd=1e9;N.forEach((n,i)=>{if(!n.main)return;const d=Math.hypot(n.x*CELL-x,n.y*CELL-y,(n.z-z)*2);if(d<bd){bd=d;b=i}});return b};
for(const l of g.ladders)console.log('ladder',l.F.join(),'z',N[l.foot].z|0,'->',N[l.top].z|0,'foot area',comp[l.foot],size[comp[l.foot]],'top area',comp[l.top],size[comp[l.top]],'main',N[l.foot].main,N[l.top].main);
const r=at(5455,65,352);console.log('radio area',comp[r],size[comp[r]]);
// every way in and out of the areas around it
const E={};N.forEach((n,i)=>{if(!n.main)return;n.nb.forEach((m,d)=>{if(m>=0&&N[m].main&&comp[m]!==comp[i]){const k=comp[i]+'('+size[comp[i]]+')->'+comp[m]+'('+size[comp[m]]+')';(E[k]??={n:0,ex:[n.x*16,n.y*16,n.z|0,N[m].z|0,(n.jump>>d&1)?'jump':'',(n.duck>>d&1)?'duck':'']}).n++}})});
const want=(process.argv[3]||"").split(",").filter(Boolean).map(Number).concat(comp[r]);for(const k in E)if(want.some(c=>k.startsWith(c+"(")||k.includes("->"+c+"(")))console.log(k,JSON.stringify(E[k]));
