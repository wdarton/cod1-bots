const fs=require('fs');const f='tools/nav/build.js';let s=fs.readFileSync(f,'utf8');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a);s=s.replace(a,()=>b)};
one("const moved=new Map();{","const moved=new Map(),tight=new Set();{");
one("if(at0<0||at0===24)return;let best","if(at0<0||at0===24)return;tight.add(w.n);let best");
one("waypoints moved away from an edge'","waypoints moved away from an edge, '+tight.size+' close to one'");
one("put it up to 8 units further in.","put it up to 8 units further in.\n// Those close to an edge also have to be hit more exactly, or the way on starts beside the plank instead of on it.");
one("${R(n.z)}),${rad(n)});`)}","${R(n.z)}),${tight.has(w.n)?6:rad(n)});`)}");fs.writeFileSync(f,s);
