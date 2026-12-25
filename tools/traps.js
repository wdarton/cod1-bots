// Lists the engine's game-syscall jump table: number -> case address, and the functions each case calls.
const fs=require('fs');const b=fs.readFileSync(process.argv[2]);const D=0x400000,h=x=>x.toString(16),u=v=>b.readUInt32LE(v-D);
const S=(a,n=60)=>{let s='';for(let i=a-D;b[i]&&s.length<n;i++)s+=String.fromCharCode(b[i]);return s};
const T0=0x401000,T1=0x575000,inT=v=>v>=T0&&v<T1;
// find "jmp [reg*4+table]" (ff 24 85/8d/95/9d imm32) near the 'Bad game system trap' reference
const str=0x59ca0c;let ref=0;for(let v=T0;v<T1;v++)if(u(v)===str){ref=v;break}
let best=null;for(let v=ref-0x3000;v<ref;v++)if(b[v-D]===0xff&&b[v-D+1]===0x24&&(b[v-D+2]&0xc7)===0x85)best=best||{at:v,tab:u(v+3)};
console.log('trap error ref',h(ref),'switch at',best&&h(best.at),'table',best&&h(best.tab),'pre',b.subarray(best.at-D-40,best.at-D).toString('hex'));
const cases=[];for(let i=0;i<140;i++){const c=u(best.tab+i*4);if(!inT(c))break;cases.push(c)}
const sorted=[...new Set(cases)].sort((a,b)=>a-b);
cases.forEach((c,i)=>{const e=Math.min(sorted[sorted.indexOf(c)+1]||c+80,c+160);const calls=[];for(let v=c;v<e;v++)if(b[v-D]===0xe8){const t=v+5+b.readInt32LE(v-D+1);if(inT(t))calls.push(h(t))}
 console.log(i,h(c),calls.join(' '))});
