const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_hq.gsc',[
["level.hq_no = r.cb_no; level.hq_origin = r.origin; }","level.hq_no = r.cb_no; level.hq_origin = r.origin; level.hq_radius = r.radius; } // 120, but 57 around one on Bocage and 93 around one on Tigertown"],
["	want = want - there; if(want < 0) want = 0;","	most = 0; l = level.hq_in[level.hq_no]; for(i = 0; i < l.size; i++) if(fits(l[i][\"o\"])) most++; if(want > most) want = most; // no more than there is room for\n	want = want - there; if(want < 0) want = 0;"],
["return (z <= 50 && distance(self.origin, level.hq_origin) <= 120 - spare); }","return (z <= 50 && distance(self.origin, level.hq_origin) <= level.hq_radius - spare * level.hq_radius / 120); }\n// Is this spot inside the circle, whatever size it has?\nfits(o) { return (distance(o, level.hq_origin) <= level.hq_radius - 6); }"],
["for(i = 0; i < list.size; i++) if(!(self claimed(list[i][\"o\"])) && maps","for(i = 0; i < list.size; i++) if(fits(list[i][\"o\"]) && !(self claimed(list[i][\"o\"])) && maps"],
["(list[at][\"next\"] & bit) && !(self claimed","(list[at][\"next\"] & bit) && fits(list[i][\"o\"]) && !(self claimed"],
["		o = list[i][\"o\"]; if(self claimed(o)) continue;","		o = list[i][\"o\"]; if(self claimed(o) || (inside && !fits(o))) continue;"],
["distance(to, level.hq_origin) <= 116); }","distance(to, level.hq_origin) <= level.hq_radius - 4); }"],
]);
