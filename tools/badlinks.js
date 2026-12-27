// node tools/badlinks.js <map...> : adds what tools/linktest.js found (testenv/<map>_links.txt) to tools/nav/badlinks.json. Then build the map again.
const fs=require('fs'),path=require('path');const F=path.join(__dirname,'nav/badlinks.json'),o=fs.existsSync(F)?JSON.parse(fs.readFileSync(F,'utf8')):{};
for(const m of process.argv.slice(2)){const f=path.join(__dirname,'../testenv',m+'_links.txt');if(!fs.existsSync(f))continue;const p=s=>s.replace(/[()\s]/g,'').split(',').map(v=>Math.round(+v)).join(),L=o[m]||[];
 for(const l of fs.readFileSync(f,'utf8').split('\n').filter(Boolean)){const[,a,b]=l.split(';'),k=[p(a),p(b)];if(!L.some(x=>x[0]===k[0]&&x[1]===k[1]))L.push(k)}if(L.length)o[m]=L;console.log(m,L.length)}
fs.writeFileSync(F,'{\n'+Object.keys(o).sort().map(m=>` "${m}": [\n  ${o[m].map(x=>JSON.stringify(x)).join(',\n  ')}\n ]`).join(',\n')+'\n}\n');
