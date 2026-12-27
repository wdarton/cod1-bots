const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'utf8');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s)}
ed('tools/nav/grid.js',[["if(e.fl<n.z-24)n.cliff=true;if(e.nz<0.7||e.fl<n.z-DROP)return null;","if(e.fl<n.z-24)n.cliff=true;if(e.nz<0.7)return null;if(e.fl<n.z-DROP){if(e.fl>=n.z-FALL&&k===KS&&rise===STEP)(n.falls??=[]).push([d,e.fl]);return null}"],
["DROP=120,","DROP=120,FALL=250/* does not hurt yet */,"]]);
ed('tools/nav/build.js',[["// ---- output\n",`// 6c. Ways out for spawn points that nobody can walk back to, such as a loft or a tower with a ladder: one way only, with a longer fall if need be.
let exits=0,shut=[];{const at=(x,y,z)=>{for(const n of g.at.get(x+','+y)||[])if(Math.abs(N[n].z-z)<=4)return n;return -1};
 for(const s of g.seeds){if(s.n<0||N[s.n].main)continue;const G=new Map([[s.n,0]]),F=new Map(),H=new Heap(),dn=new Set();H.push(0,s.n);let end=-1;
  while(H.n){const[k,n]=H.pop();if(dn.has(n))continue;dn.add(n);if(N[n].main){end=n;break}if(dn.size>40000)break;const go=(m,c,how)=>{if(m>=0&&!dn.has(m)&&k+c<(G.get(m)??1e9)){G.set(m,k+c);F.set(m,[n,how]);H.push(k+c,m)}};
   for(let d=0;d<8;d++){const m=N[n].nb[d];if(m>=0)go(m,linkCost(n,d,m),special(n,d)?((N[n].jump>>d&1?J:0)|(N[n].duck>>d&1?C:0)|(N[n].z-N[m].z>24?D:0)):0)}for(const[d,z]of N[n].falls||[])go(at(N[n].x+DX[d],N[n].y+DY[d],z),40,D)}
  if(end<0){shut.push(s);continue}
  const p=[],how=[];for(let n=end;n!==undefined;){p.unshift(n);const f=F.get(n);how.unshift(f?f[1]:0);n=f&&f[0]}
  let i=0,a=addWp(p[0]);while(i<p.length-1){let j=i+1,f=how[j];if(!f)for(let k=i+2;k<p.length&&!how[k];k++)if(straight(p[i],p[k],0))j=k;const b=addWp(p[j]);if(!W[a].to.has(b))link(a,b,f);a=b;i=j}
  if(W[a].n!==W[own[end]].n){const r=route(end,W[own[end]].n);if(r)join(r.path)}exits++}
 console.log(map+': '+exits+' spawn points with a one-way path out, '+shut.length+' without any'+(shut.length?': '+shut.slice(0,6).map(s=>s.cls.replace('mp_','').replace('_spawn','')+' '+[s.x,s.y,s.z]).join(' | '):''))}
// ---- output
`],["for(const q of g.seeds)if(q.n>=0&&N[q.n].main&&!done.has(q.x+','+q.y))","for(const q of g.seeds)if(q.n>=0&&(N[q.n].main||wpAt.has(q.n))&&!done.has(q.x+','+q.y))"],
["let o=c.find(([,j])=>straight(q.n,W[j].n));if(!o)o=[0,own[q.n]];","let o=N[q.n].main?c.find(([,j])=>straight(q.n,W[j].n)):[0,wpAt.get(q.n)];if(!o)o=[0,own[q.n]];"]]);
