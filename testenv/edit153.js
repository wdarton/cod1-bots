const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('tests/team/maps/MP/gametypes/_codbots_teamtest.gsc',[
["walks about: follow me, hold, regroup, fall back, both flanks, move in, suppressing fire\n","walks about: follow me, hold, regroup, fall back\n//   w  the same person stands still: both flanks, move in, suppressing fire, and what becomes of an order when the person dies\n"],
["if(c == \"v\") voices();","if(c == \"v\" || c == \"w\") voices(c);"],["voices()\n{","voices(c)\n{"],
["	// follow me\n	p speaks","	if(c == \"w\") { still(b, p); return; }\n	// follow me\n	p speaks"],
["	wait 12;\n	// round the left","}\nstill(b, p)\n{\n	// round the left"],
]);
let p='tests/team/maps/MP/gametypes/_codbots_teamtest.gsc',s=fs.readFileSync(p,'latin1');s=s.replace('still() { self.codbot_busy','keepStill() { self.codbot_busy').replace('b[i] still();','b[i] keepStill();');fs.writeFileSync(p,s,'latin1');
ed('tools/teamtest.js',[["CASES=\"c p v\", one server","CASES=\"c p v w\", one server"],["process.env.CASES||'c p v'","process.env.CASES||'c p v w'"]]);
