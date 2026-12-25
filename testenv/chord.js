const fs=require('fs');
// length of the line a..b inside one shape
const chord=(o,a,b)=>{const d=[b[0]-a[0],b[1]-a[1],b[2]-a[2]],L=Math.hypot(...d),h=o.h,l=o.lean||0,x=a[0]-o.cx,y=a[1]-o.cy,z=a[2]-o.cz,p=[(x*o.c+y*o.s-l*z)/h[0],(y*o.c-x*o.s)/h[1],z/h[2]],e=[(d[0]*o.c+d[1]*o.s-l*d[2])/h[0],(d[1]*o.c-d[0]*o.s)/h[1],d[2]/h[2]];
 if(o.type===1){const A=e[0]**2+e[1]**2+e[2]**2,B=p[0]*e[0]+p[1]*e[1]+p[2]*e[2],C=p[0]**2+p[1]**2+p[2]**2-1.1,D=B*B-A*C;if(D<=0)return 0;const q=Math.sqrt(D);return Math.max(0,Math.min(1,(-B+q)/A)-Math.max(0,(-B-q)/A))*L}
 let lo=0,hi=1;for(let i=0;i<3;i++){if(Math.abs(e[i])<1e-6){if(Math.abs(p[i])>1)return 0;continue}let u=(-1-p[i])/e[i],v=(1-p[i])/e[i];if(u>v)[u,v]=[v,u];lo=Math.max(lo,u);hi=Math.min(hi,v)}return Math.max(0,hi-lo)*L};
module.exports={chord};if(require.main!==module)return;
let m;for(const l of fs.readFileSync('tests/bushview/maps/MP/gametypes/_codbots_bushview.gsc','utf8').split('\n')){const c=l.match(/case "(\w+)"/);if(c){m={n:c[1],F:JSON.parse(fs.readFileSync(`testenv/${c[1]}_foliage.json`))};m.i=0}const g=l.match(/shot\("(\w+)", \(([^)]*)\), \(([^)]*)\)/);if(!g)continue;const a=g[2].split(',').map(Number),b=g[3].split(',').map(Number);
 const row=[];for(const [w,z] of [['chest',42],['head',60]]){const by={};for(const o of m.F){const k=chord(o,[a[0],a[1],a[2]+62],[b[0],b[1],b[2]+z+2]);if(k>1)by[o.kind]=Math.round((by[o.kind]||0)+k)}row.push(w+' '+JSON.stringify(by))}console.log(m.n,String(m.i++).padStart(2,'0'),g[1],Math.round(Math.hypot(a[0]-b[0],a[1]-b[1])),row.join('  '))}
