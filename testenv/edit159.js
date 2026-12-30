const fs=require('fs');const f='tests/sd/maps/MP/gametypes/_codbots_sdtour.gsc';let s=fs.readFileSync(f,'utf8');
const r=(a,b)=>{if(s.split(a).length!==2)throw new Error(a);s=s.replace(a,()=>b)};
r('for(i = 0; i < 12; i++)\r\n'.replace('\r\n',s.includes('\r\n')?'\r\n':'\n'),'for(i = 0; i < 40; i++)'+(s.includes('\r\n')?'\r\n':'\n'));
r('if(i > 8) o = a;','if(i > 30) o = a;');
r('if(i <= 8 && !(walkable(a, o, 24) && walkable(a, o, 50))) continue; ','if(i <= 30 && !(walkable(a, o, 24) && walkable(a, o, 50) && beside(n, o))) continue; ');
r('plants(n)'+(s.includes('\r\n')?'\r\n':'\n'),'// tools/nav/sd.js sees to it that there is one of these within 48 units of wherever in the zone a person can stand\nbeside(n, o) { l = level.sd_plant[n]; for(i = 0; i < l.size; i++) if(distance(l[i]["o"], o) < 48) return true; l = level.sd_near[n]; for(i = 0; i < l.size; i++) if(distance(l[i]["o"], o) < 48) return true; return false; }\nplants(n)'+(s.includes('\r\n')?'\r\n':'\n'));
fs.writeFileSync(f,s);
