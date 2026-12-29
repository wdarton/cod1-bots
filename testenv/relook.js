// node testenv/relook.js <map> x,y,z [radius] : walkable cells around a point in Retrieval, with height, whether they are joined to the rest, and what is solid there
const {prepare}=require('../tools/nav/places.js');const [map,at,r='120']=process.argv.slice(2),b=at.split(',').map(Number),X=prepare(map,['re','retrieval'],/retrieval_spawn/),{N,P,up,d3,clear,g}=X;
const c=N.map((n,i)=>i).filter(i=>Math.hypot(P(i)[0]-b[0],P(i)[1]-b[1])<+r&&Math.abs(P(i)[2]-b[2])<200);const by={};for(const i of c){const k=Math.round(P(i)[2]/8)*8+(N[i].main?' joined':' cut off')+(N[i].crouch?' low':'');(by[k]??=[]).push(i)}
for(const k in by){const l=by[k],n=l.slice().sort((p,q)=>d3(P(p),b)-d3(P(q),b))[0];console.log(k,l.length,'closest',P(n).join(),'eye',Math.round(d3(up(n,60),b)),'clear',l.filter(i=>clear(up(i,58),[b[0],b[1],b[2]+6])).length)}
console.log('solid here',JSON.stringify(g.V.column(b[0],b[1],'1_1').map(s=>s.slice(0,2).map(Math.round)).filter(s=>s[1]>b[2]-200&&s[0]<b[2]+200)));
