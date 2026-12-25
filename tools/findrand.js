const fs=require('fs');const b=fs.readFileSync(process.argv[2]);const D=0x400000; // .text raw 0x1000 == va 0x401000
const end=0x176000,h=x=>x.toString(16);let r=b.indexOf(Buffer.from('fd430300','hex'));console.log('LCG const at',h(r+D));
let hits=[];while(r>0&&r<end){hits.push(r);r=b.indexOf(Buffer.from('fd430300','hex'),r+1)}
for(const x of hits){let s=x;while(!(b[s-1]===0x90||b[s-1]===0xcc||b[s-1]===0xc3)&&x-s<60)s--;console.log('func start',h(s+D));
 const c=[];for(let i=0x1000;i<end;i++)if(b[i]===0xe8&&i+5+b.readInt32LE(i+1)===s)c.push(h(i+D));console.log(c.length,'callers:',c.join(' '))}
