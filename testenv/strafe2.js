const fs=require('fs');const b=fs.readFileSync('CoD1/Call of Duty Game of the Year Edition/Main/game_mp_x86.dll');const T=0x1000,E=0x55000,va=i=>(0x20000000+i).toString(16);const calls={};
for(let i=T;i<T+E;i++){if(b[i]!==0x6a||b[i+1]>9)continue;let j=i+2;for(let k=0;k<9;k++,j++)if(b[j]===0xe8){const t=j+5+b.readInt32LE(j+1);if(t>T&&t<T+E)(calls[t]??=[]).push([i,b[i+1]]);break}}
// the function that is called with many different condition numbers
const best=Object.entries(calls).map(([t,l])=>[+t,new Set(l.map(x=>x[1])).size,l]).filter(x=>x[1]>=4).sort((a,b)=>b[1]-a[1]).slice(0,4);for(const[t,n,l]of best){console.log(va(t),n,'different numbers:',l.map(x=>va(x[0])+':'+x[1]).join(' '))}
for(const[t,n,l]of best.slice(0,1))for(const[i,v]of l.filter(x=>x[1]>=7))console.log(v,va(i),b.subarray(i-110,i+24).toString('hex').replace(/(..)/g,'$1 '));
