// node testenv/legstep.js <dir> <from-to...> : how much the legs change from one 10 ms picture to the next, body movement taken out. Regular zeros mean the animation skips pictures.
const fs=require('fs'),{tga}=require('./tga.js');const [dir,...R]=process.argv.slice(2);const T=JSON.parse(fs.readFileSync(dir+'.json')),f=fs.readdirSync(dir).sort(),W=800,lum=c=>(c[0]*3+c[1]*6+c[2])/10;const cache={},pic=i=>cache[i]??=(()=>{const t=tga(dir+'/'+f[i]),a=new Uint8Array(W*330);for(let y=130;y<330;y++)for(let x=0;x<W;x++)a[y*W+x]=lum(t.at(x,y));return a})();
for(const r of R){const [a,b]=r.split('-').map(Number),S=[];for(let i=a+1;i<b;i++){const p=pic(i-1),q=pic(i),cx=Math.round(T[i].x),cy=Math.round(T[i].y);let best=1e18;
  // legs = lower half of the figure; try small shifts so that plain movement does not count
  for(let dx=-3;dx<=5;dx++){let e=0;for(let y=cy+8;y<cy+46;y++)for(let x=Math.max(8,cx-30);x<Math.min(W-8,cx+30);x++){const d=q[y*W+x+0]-p[y*W+x-dx];e+=d*d}if(e<best)best=e}S.push(Math.sqrt(best/(38*60)))}
 console.log(r,S.map(v=>v.toFixed(1)).join(' '))}
