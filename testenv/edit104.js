const fs=require('fs');let f='tools/nav/build.js',s=fs.readFileSync(f,'utf8');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a.slice(0,80));s=s.replace(a,()=>b)};
one("// ---- output\n",`// 6e. Links that did not work in the game, three times out of three (tools/linktest.js, kept in badlinks.json): out if there is another way, otherwise only as a last resort.
{const bad=(JSON.parse(fs.readFileSync(__dirname+'/badlinks.json','utf8'))[map]||[]),P=i=>{const n=N[W[i].n];return(moved.get(W[i].n)||[n.x*CELL,n.y*CELL]).concat(R0(n.z)).join()},at=new Map(W.map((w,i)=>[P(i),i]));let out=0,dear=0,gone=0;
 for(const[p,q]of bad){const a=at.get(p),b=at.get(q);if(a===undefined||b===undefined||!W[a].to.has(b)){gone++;continue}const e=W[a].to.get(b);W[a].to.delete(b);if(via(a,b,9000)<Infinity)out++;else{W[a].to.set(b,{...e,c:e.c+4000});dear++}}
 if(bad.length)console.log(map+': '+out+' links left out that did not work in the game, '+dear+' only as a last resort'+(gone?', '+gone+' no longer there':''))}
// ---- output
`);one("const moved=new Map(),tight=new Set();","const R0=Math.round,moved=new Map(),tight=new Set();");fs.writeFileSync(f,s);
