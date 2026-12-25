// node testenv/track.js <dir> : where the moving figure is in every picture (centre, size)
const fs=require('fs'),{tga}=require('./tga.js');const dir=process.argv[2],files=fs.readdirSync(dir).sort();const P=files.map(f=>tga(dir+'/'+f));const W=P[0].w,H=P[0].h;
// background: the median of a few pictures at every pixel
const pick=[...Array(9)].map((_,i)=>P[Math.floor((i+.5)*P.length/9)]);const bg=new Uint8Array(W*H);const lum=c=>(c[0]*3+c[1]*6+c[2])/10;for(let y=0;y<H;y++)for(let x=0;x<W;x++)bg[y*W+x]=pick.map(p=>lum(p.at(x,y))).sort((a,b)=>a-b)[4];
const out=P.map((p,i)=>{const cx=[];let m=0,sx=0,sy=0,y1=0,x0=W,x1=0;for(let y=60;y<H-110;y++)for(let x=0;x<W;x++)if(Math.abs(lum(p.at(x,y))-bg[y*W+x])>18){m++;sx+=x;sy+=y;}return{i,m,x:m?sx/m:0,y:m?sy/m:0}});fs.writeFileSync(dir+'.json',JSON.stringify(out));console.log(out.filter((o,i)=>i%12===0).map(o=>o.i+':'+o.x.toFixed(0)+','+o.y.toFixed(0)+','+o.m).join('  '));
