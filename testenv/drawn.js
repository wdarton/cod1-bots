// node testenv/drawn.js <dir> <log> <from> <count> <passStartPicture> <pass> : speed of the figure as drawn (from its head and back), next to the speed on the server
const fs=require('fs'),{tga}=require('./tga.js');const [dir,log,A,N,S,M]=process.argv.slice(2);const f=fs.readdirSync(dir).sort(),P=f.map(x=>tga(dir+'/'+x)),W=P[0].w,lum=c=>(c[0]*3+c[1]*6+c[2])/10,Y0=140,Y1=345;
const pick=[...Array(11)].map((_,i)=>P[Math.floor((i+.5)*P.length/11)]),bg=new Float32Array(W*450);for(let y=Y0;y<Y1;y++)for(let x=0;x<W;x++)bg[y*W+x]=pick.map(p=>lum(p.at(x,y))).sort((a,b)=>a-b)[5];
// match the upper body of picture i against picture i+k at sub-pixel shifts: legs do not disturb that
const T=JSON.parse(fs.readFileSync(dir+'.json'));const prof=i=>{const t=P[i],o=[];for(let x=0;x<W;x++){let s=0;for(let y=Math.round(T[i].y-46);y<T[i].y+2;y++)s+=Math.max(0,Math.abs(lum(t.at(x,y))-bg[y*W+x])-8);o.push(s)}return o};
const cen=i=>{const p=prof(i),c=Math.round(T[i].x);let s=0,m=0;for(let x=Math.max(0,c-34);x<Math.min(W,c+20);x++){s+=p[x]*x;m+=p[x]}return s/m};
const X=[];for(let i=+A;i<+A+ +N;i++)X.push(cen(i));const L=[...fs.readFileSync(log,'latin1').matchAll(new RegExp('LG;'+M+';(\\d+);(\\d+);\\((-?[\\d.]+), (-?[\\d.]+)','g'))].map(m=>({t:+m[1],b:+m[2],x:+m[3],y:+m[4]}));const sp=L.map((q,i)=>i?Math.hypot(q.x-L[i-1].x,q.y-L[i-1].y)*20:0);
const g=[];for(let i=5;i<X.length;i+=5)g.push(((X[i]-X[i-5])).toFixed(0));console.log('drawn, pixels per 100 ms:',g.join(' '));console.log('server, units per second:',sp.map(v=>v.toFixed(0)).join(' '));
