const fs=require('fs');const f='tests/ladder/maps/MP/gametypes/_codbots_ladder.gsc';let s=fs.readFileSync(f,'latin1');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a.slice(0,70));s=s.replace(a,()=>b)};
one("if(isDefined(f) && f >= 8) {","r = level.nav_f[b + \"_\" + a]; both = (isDefined(r) && r >= 8); if(isDefined(f) && f >= 8 && !(both && level.nav_o[b][2] < level.nav_o[a][2])) { level.ld_both[n] = both;");
one('logPrint("LD;" + n + " ways\\n");','logPrint("LD;" + n + " ladders\\n");');
one("		i = level.ld_next; level.ld_next++; a = level.ld_a[i]; b = level.ld_b[i]; up","		i = level.ld_next; level.ld_next++; self way(level.ld_a[i], level.ld_b[i]); if(level.ld_both[i]) self way(level.ld_b[i], level.ld_a[i]); // one after the other: nobody else on this ladder\n		level.ld_done++;\n	}\n}\nway(a, b)\n{\n		up");
{const t="\t\tlevel.ld_done++;\n\t}\n}\n",k=s.lastIndexOf(t);if(k<0)throw 1;s=s.slice(0,k)+"}\n"+s.slice(k+t.length)}
fs.writeFileSync(f,s,'latin1');
