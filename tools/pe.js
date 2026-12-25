// Tiny PE helper: node tools/pe.js <file> sections | xref <hexVA|fileoff:hex> | bytes <hexVA> <len>
const fs=require('fs');const b=fs.readFileSync(process.argv[2]);const pe=b.readUInt32LE(0x3c),n=b.readUInt16LE(pe+6),o=b.readUInt16LE(pe+20),base=b.readUInt32LE(pe+24+28);
const S=[];for(let i=0;i<n;i++){const p=pe+24+o+40*i;S.push({name:b.toString('latin1',p,p+8).replace(/\0/g,''),vs:b.readUInt32LE(p+8),va:base+b.readUInt32LE(p+12),rs:b.readUInt32LE(p+16),rp:b.readUInt32LE(p+20)})}
const f2v=f=>{const s=S.find(s=>f>=s.rp&&f<s.rp+s.rs);return s&&f-s.rp+s.va},v2f=v=>{const s=S.find(s=>v>=s.va&&v<s.va+s.rs);return s&&v-s.va+s.rp};
const [,,,c,a,l]=process.argv;const h=x=>x.toString(16);
if(c==='sections')S.forEach(s=>console.log(s.name,'va',h(s.va),'vs',h(s.vs),'raw',h(s.rp),h(s.rs)));
if(c==='bytes'){const f=v2f(parseInt(a,16));console.log(b.subarray(f,f+(+l)).toString('hex'))}
if(c==='xref'){let v=a.startsWith('fileoff:')?f2v(parseInt(a.slice(8),16)):parseInt(a,16);console.log('VA',h(v));const t=S[0];
 for(let i=t.rp;i<t.rp+t.rs-4;i++){if(b.readUInt32LE(i)===v)console.log('abs @',h(f2v(i)));if((b[i]===0xe8||b[i]===0xe9)&&((f2v(i)+5+b.readInt32LE(i+1))>>>0)===v)console.log(b[i]===0xe8?'call @':'jmp @',h(f2v(i)))}}
