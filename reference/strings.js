const fs=require('fs');const b=fs.readFileSync(process.argv[2]).toString('latin1');
for(const m of b.matchAll(/[\x20-\x7e]{4,}/g))console.log(m.index.toString(16)+'\t'+m[0]);
