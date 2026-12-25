// node testenv/head.js <dir> <log> <from> <count> <pictures per 50 ms> <pass> <picture of server time 0 of the pass> : follows the runner's head from picture to picture
const fs=require('fs'),{tga}=require('./tga.js');const [dir,log,A,N,K,M,S]=process.argv.slice(2).map((v,i)=>i>1?+v:v);const f=fs.readdirSync(dir).sort(),lum=c=>(c[0]*3+c[1]*6+c[2])/10,T=JSON.parse(fs.readFileSync(dir+'.json'));const cache={},pic=i=>cache[i]??=(()=>{const t=tga(dir+'/'+f[i]),a=new Float32Array(800*300);for(let y=100;y<300;y++)for(let x=0;x<800;x++)a[y*800+x]=lum(t.at(x,y));return a})();
// head = top of the dark figure: the darkest compact blob in the upper quarter round the centre
const W=9,H=7;function find(i,x0,y0,tpl,rx,ry){const p=pic(i);let b=1e18,bx=0,by=0;const E={};for(let dy=-ry;dy<=ry;dy++)for(let dx=-rx;dx<=rx;dx++){let e=0;for(let y=-H;y<=H;y++)for(let x=-W;x<=W;x++){const d=p[(y0+dy+y)*800+x0+dx+x]-tpl[(y+H)*(2*W+1)+x+W];e+=d*d*(Math.hypot(x/W,y/H)<1?1:.15)}E[dx+','+dy]=e;if(e<b){b=e;bx=dx;by=dy}}
 const l=E[(bx-1)+','+by],r=E[(bx+1)+','+by];const sub=l!==undefined&&r!==undefined?(l-r)/(2*(l-2*b+r)):0;return{x:x0+bx,y:y0+by,sx:x0+bx+sub}}
const cut=(i,x0,y0)=>{const p=pic(i),t=new Float32Array((2*W+1)*(2*H+1));for(let y=-H;y<=H;y++)for(let x=-W;x<=W;x++)t[(y+H)*(2*W+1)+x+W]=p[(y0+y)*800+x0+x];return t};
// start: darkest 14x8 window above the centre
let i=A,c=T[i],b=1e9,hx=0,hy=0;{const p=pic(i);for(let y=Math.round(c.y)-66;y<c.y-30;y++)for(let x=Math.round(c.x)-20;x<c.x+34;x++){let s=0;for(let v=-3;v<=3;v++)for(let u=-6;u<=6;u++)s+=p[(y+v)*800+x+u];if(s<b){b=s;hx=x;hy=y}}}
const X=[hx];let sx=hx;for(let k=1;k<N;k++){const tpl=cut(i+k-1,hx,hy),r=find(i+k,hx+6*(5/ (K*2))|0,hy,tpl,9,2);sx+=r.sx-hx;hx=r.x;hy=r.y;X.push(r.sx)}
const v=[];for(let k=K;k<X.length;k+=K)v.push(X[k]-X[k-K]);const med=[...v].sort((a,b)=>a-b)[v.length>>1];
const L=[...fs.readFileSync(log,'latin1').matchAll(new RegExp('LG;'+M+';(\\d+);(\\d+);\\((-?[\\d.]+), (-?[\\d.]+)','g'))].map(m=>({t:+m[1],x:+m[3],y:+m[4]})),sp=L.map((q,i)=>i?Math.hypot(q.x-L[i-1].x,q.y-L[i-1].y)*20:0);const off=Math.round((A-S)/K);
console.log('drawn  ',v.map(q=>(q/med*218).toFixed(0).padStart(4)).join(''));console.log('server ',sp.slice(off,off+v.length+4).map(q=>q.toFixed(0).padStart(4)).join(''));
