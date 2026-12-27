// node testenv/brush.js <map> x y z r : solid brushes near a point with their boxes and planes
const {load}=require('../tools/nav/bsp.js');const [m,x,y,z,r]=process.argv.slice(2).map((v,i)=>i?+v:v);const w=load('reference/bsp/'+m+'.bsp');console.log(Object.keys(w),w.brushes.length,Object.keys(w.brushes[0]));
for(const b of w.brushes)if(b.min[0]<x+r&&b.max[0]>x-r&&b.min[1]<y+r&&b.max[1]>y-r&&b.min[2]<z+r&&b.max[2]>z-r)console.log(b.min.map(Math.round).join(),'..',b.max.map(Math.round).join(),b.solid,b.ladder,JSON.stringify((b.planes||[]).length>6?b.planes.slice(6):[]).slice(0,120));
