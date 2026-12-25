// game DLL syscall wrappers: list "6a NN ... ff15/ff 15 [syscall]" functions after dllEntry with their callers count
const b=require('fs').readFileSync(process.argv[2]);const D=0x20000000;let out=[];
for(let v=0x3b530;v<0x3c200;v++){if(b[v]===0xff&&b[v+1]===0x15&&b.readUInt32LE(v+2)===0x2006d684){let p=v;while(!(b[p-1]===0x90&&b[p]!==0x90))p--;let n=null;for(let q=v-2;q>=p;q--)if(b[q]===0x6a&&n===null)n=b[q+1];out.push((D+p).toString(16)+':'+n+':'+b.subarray(p,v).toString('hex'))}}
console.log(out.join('\n'));
