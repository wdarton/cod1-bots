const fs=require('fs');let f='tests/smooth/maps/MP/gametypes/_codbots_smooth.gsc',s=fs.readFileSync(f,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once: '+a.slice(0,90);s=s.replace(a,()=>b)};
rep(`		self maps\\mp\\gametypes\\_codbots_nav::stopMoving(); self.nav_from`,`		if(getCvar("smooth_to") != "") { b = getCvarInt("smooth_to"); a = getCvarInt("smooth_from"); if(k % 2 == 1) a = getCvarInt("smooth_from2"); wait k * 1.2; } // one long route for everyone
		self maps\\mp\\gametypes\\_codbots_nav::stopMoving(); self.nav_from`);
rep(`getTime() - t < 30000)`,`getTime() - t < 30000 + 60000 * (getCvar("smooth_to") != ""))`);
fs.writeFileSync(f,s,'latin1');
