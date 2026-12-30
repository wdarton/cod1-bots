const fs=require('fs'),p='tests/bel/maps/MP/gametypes/_codbots_beltour.gsc';let s=fs.readFileSync(p,'latin1');
const a="	t(\"sides as large as they should be\", odd * 20 < n";if(s.split(a).length!==2)throw 1;
s=s.replace(a,"	for(k = 0; k < 5 && level.bt_turns < 6; k++) { l = bots(\"allies\"); h = bots(\"axis\"); if(l.size > 0 && h.size > 0) h[0] kills(l[0]); wait 9; } // the hunted did too well: help the hunters\n"+a);
fs.writeFileSync(p,s,'latin1');
