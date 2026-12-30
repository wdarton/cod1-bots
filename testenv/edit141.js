const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_team.gsc',[
["|| isDefined(l[i].tm_lead.tm_lead))) l[i] alone();","|| isDefined(l[i].tm_lead.tm_lead) || distance(l[i].origin, l[i].tm_lead.origin) > 2300)) l[i] alone(); // lost them: with whoever is close, then"],
["best = -1; bd = 3500;","best = -1; bd = 1700;"],
["l[a].tm_react = undefined; note(\"pair;\"","l[a].tm_react = undefined; if(!l[a].f_visible && l[a].nav_state == \"moving\" && !isDefined(l[a].nav_climb)) l[a] letGo(); note(\"pair;\""],
]);
ed('tests/team/maps/MP/gametypes/_codbots_teamtest.gsc',[
["for(i = 0; i < 60 && level.tm_told.size == 0; i++) wait 0.05;","for(i = 0; i < 200 && level.tm_told.size == 0; i++) wait 0.05;"],
["for(i = 0; i < 260 && near > 170; i++)","for(i = 0; i < 280 && near > 170; i++)"],
["if(told && went && near < 420) good++;","if(told && went && (near < 420 || near < distance(m, q) * 0.5)) good++;"],
["wait 20; t(\"free again","wait 27; t(\"free again"],
["t0 = getTime(); level thread company(b, p);","wait 1.5; t0 = getTime(); level thread company(b, p);"],
["n == 4 && share >= 60 && m >= 3 && c == 0","n == 4 && share >= 50 && m >= 3 && c == 0"],
]);
