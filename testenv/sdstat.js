// node testenv/sdstat.js <instance...> : how the rounds of a Search and Destroy match have gone so far
const fs=require('fs');const src=fs.readFileSync('tools/matchtest.js','utf8'),fn=src.slice(src.indexOf('function rounds('),src.indexOf('const jobs=[]'));const rounds=eval('('+fn.trim()+')');
for(const i of process.argv.slice(2)){let g='';try{g=fs.readFileSync(`testenv/${i}/codbots/games_mp.log`,'latin1')}catch{continue}const m=(/mapname.(mp_\w+)/.exec(g)||[])[1];console.log(i,m,(g.trimEnd().split('\n').pop().match(/\d+:\d+/)||[''])[0],rounds(g).replace(/\n\s*/g,' | '))}
