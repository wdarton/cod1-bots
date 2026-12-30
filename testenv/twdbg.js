const fs=require('fs');if(process.argv[2]==='patch'){const p='testenv/mod_twD/maps/MP/gametypes/_codbots_skill.gsc';let s=fs.readFileSync(p,'latin1');s=s.replace('	record(attacker, self); //','	dbg(attacker, self); record(attacker, self); //');
s+=`
dbg(a, v)
{
	if(!isPlayer(a) || a == v || !isDefined(a.codbot) || !isDefined(v.codbot)) return; logPrint("DBK;" + a.s["teamwork"] + ";" + v.s["teamwork"] + ";" + (int)distance(a.origin, v.origin) + ";killer " + st(a, v) + ";victim " + st(v, a) + "\\n");
}
st(p, q)
{
	n = 0; m = 0; l = getEntArray("player", "classname"); for(i = 0; i < l.size; i++) if(l[i] != p && l[i].sessionstate == "playing" && l[i].pers["team"] == p.pers["team"]) { if(distance(l[i].origin, p.origin) < 700) n++; if(isDefined(l[i].f_target) && l[i].f_target == q && l[i].f_visible) m++; }
	r = "none"; if(isDefined(p.tm_lead)) r = "follows"; else if(isDefined(p.tm_will) && p.tm_will) r = "leads"; h = 0; if(isDefined(p.tm_helps) && getTime() - p.tm_helps < 12000) h = 1; sees = 0; if(isDefined(p.f_target) && p.f_target == q && p.f_visible) sees = 1; mv = 0; if(p.cb_speed > 60) mv = 1; return r + ",near " + n + ",also " + m + ",helps " + h + ",sees " + sees + ",moves " + mv + ",rest " + isDefined(p.tm_rest);
}
`;fs.writeFileSync(p,s,'latin1');process.exit()}
const P=x=>Object.fromEntries(x.split(',').map((x,i)=>i?x.split(' '):['r',x]));const L=fs.readFileSync('testenv/dbk.txt','latin1').split('\n').map(l=>/DBK;(\d+);(\d+);(\d+);killer (.*);victim (.*)/.exec(l)).filter(Boolean).map(m=>({a:+m[1],v:+m[2],K:P(m[4]),V:P(m[5])}));
const c={};for(const k of L)for(const[side,o,w]of[[k.a,k.K,'win'],[k.v,k.V,'loss']]){const t=side>50?'team':'solo';for(const key of['all',t==='team'?'role '+o.r:'role -','near '+Math.min(2,+o.near),'also '+Math.min(2,+o.also),'helps '+o.helps,'moves '+o.moves,'sees '+o.sees,'rest '+o.rest]){const q=c[t+' '+key]=c[t+' '+key]||{win:0,loss:0};q[w]++}}
for(const k of Object.keys(c).sort())console.log(k.padEnd(20),c[k].win,c[k].loss,(c[k].win/(c[k].win+c[k].loss)).toFixed(2));
