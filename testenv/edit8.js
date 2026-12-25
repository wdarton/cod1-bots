const fs=require('fs');let f='mod/maps/MP/gametypes/_codbots_nav.gsc',s=fs.readFileSync(f,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once: '+a.slice(0,90);s=s.replace(a,()=>b)};
rep(`turnsAfter(t, o)
{
	n = level`,`turnsAfter(t, o)
{
	if(!isDefined(level.nav_f[self.nav_path[self.nav_i] + "_" + self.nav_path[self.nav_i + 1]])) return false;
	n = level`);
rep(`// brake for a sharp corner`,`// brake for a corner into a jump or a low gap`);
fs.writeFileSync(f,s,'latin1');
f='tests/smooth/maps/MP/gametypes/_codbots_smooth.gsc';s=fs.readFileSync(f,'latin1');
rep(`w = self.nav_i + "/" + self.nav_path.size;`,`{ w = self.nav_i + "/" + self.nav_path.size; r = 0; if(self.nav_i < self.nav_path.size) r = level.nav_r[self.nav_path[self.nav_i]]; if(self.nav_i > 0 && level.nav_r[self.nav_path[self.nav_i - 1]] < r) r = level.nav_r[self.nav_path[self.nav_i - 1]]; if(r < 20) w = w + "T"; }`);
fs.writeFileSync(f,s,'latin1');
