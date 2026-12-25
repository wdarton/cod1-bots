// where the runner's front and back edges are on screen, every 10 ms
const fs=require('fs'),{tga}=require('./tga.js');const dir='testenv/runby_fine',files=fs.readdirSync(dir).sort();const bg=tga(dir+'/'+files[files.length-20]);const r=[];
for(let k=395;k<485;k++){const t=tga(dir+'/'+files[k]);let sx=0,m=0;for(let y=140;y<235;y++)for(let x=60;x<390;x++){const a=t.at(x,y),b=bg.at(x,y);if(Math.abs(a[0]-b[0])+Math.abs(a[1]-b[1])+Math.abs(a[2]-b[2])>45){sx+=x;m++}}r.push(m>60?sx/m:NaN)}
console.log(r.map(v=>v.toFixed(1)).join(' '));const d=r.slice(1).map((v,i)=>v-r[i]);console.log('steps',d.map(v=>v.toFixed(1)).join(' '));
