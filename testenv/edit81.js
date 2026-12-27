const fs=require('fs');const f='mod/maps/MP/gametypes/_codbots_nav.gsc';let s=fs.readFileSync(f,'latin1');const rep=(a,b,n)=>{if(s.split(a).length!==n+1)throw Error((s.split(a).length-1)+': '+a.slice(0,80));s=s.split(a).join(b)};
rep("self.nav_replan = 0; self.nav_slips = [];","self.nav_replan = 0; self.nav_slips = []; self.nav_falls = 0;",2);
rep("		self.nav_replan = getTime() + 1500; self.nav_from = undefined; self press(0);\n","		self.nav_replan = getTime() + 1500; self.nav_from = undefined; self press(0); self.nav_falls++;\n",1);
rep("+ self.origin + \";\" + t + \"\\n\");\n		self thread plan(); return;","+ self.origin + \";\" + t + \"\\n\");\n		if(self.nav_falls >= 4) { self.nav_state = \"failed\"; return; } // not a place for us: go somewhere else\n		self thread plan(); return;",1);
fs.writeFileSync(f,s,'latin1');
