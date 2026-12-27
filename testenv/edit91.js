const fs=require('fs');const f='tools/nav/build.js';let s=fs.readFileSync(f,'utf8');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a);s=s.replace(a,()=>b)};
one("floor=(x,y,z)=>{let f=-1e9;for(const i of S.column(x,y,KI))if(i[1]<=z+8)f=Math.max(f,i[1]);return f}","floor=(x,y,z,k=KI)=>{let f=-1e9;for(const i of S.column(x,y,k))if(i[1]<=z+8)f=Math.max(f,i[1]);return f}");
one("Math.abs(floor(x+a,y+b,n.z)-n.z)>8","Math.abs(floor(x+a,y+b,n.z,KS)-n.z)>8");one("for(const r of[5,10])","for(const r of[5,10,15])");one("at0===16","at0===24");fs.writeFileSync(f,s);
