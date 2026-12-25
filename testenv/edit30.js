const fs=require('fs');let f='tests/runby/maps/MP/gametypes/_codbots_runby.gsc',s=fs.readFileSync(f,'latin1');
const sub=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a);s=s.replace(a,()=>b)};
sub('a = level.nav_o[randomInt(level.nav_o.size)]; y = randomInt(360); f = anglesToForward','seed = (seed * 137 + 4159) % 100003; a = level.nav_o[seed % level.nav_o.size]; seed = (seed * 137 + 4159) % 100003; y = seed % 360; f = anglesToForward');
sub('	ok = false;\n	for(k = 0; k < 6000','	ok = false; seed = getCvarInt("runby_seed");\n	for(k = 0; k < 20000');
fs.writeFileSync(f,s,'latin1');
