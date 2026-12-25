const fs=require('fs');const D='mod/maps/MP/gametypes/';let f,s;const open=(n,d=D)=>{f=d+n;s=fs.readFileSync(f,'latin1');s=s.replace(/\r\n/g,'\n')},save=()=>fs.writeFileSync(f,s,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once ('+(s.split(a).length-1)+'): '+a.slice(0,90);s=s.replace(a,()=>b)};
open('_codbots_nav.gsc');
rep(`if(isDefined(self.nav_glance)) face = a[1] + within(wrap(face - a[1]), 65); }`,`
			if(isDefined(self.nav_glance)) // only a noise: run on with the view turned half towards it, unless it is behind us
			{
				x = wrap(face - a[1]); if(x > 115 || x < -115) x = 0; else if(x > 22) x = 45; else if(x < -22) x = -45; else x = 0;
				face = a[1] + x; if(x == 0) pitch = 0;
			}
		}`);
rep(`if(!aside) face = a[1] + within(wrap(face - a[1]), 40);`,`if(!aside) face = a[1] + within(wrap(face - a[1]), 25);`);
rep(`	else if(free && !aside && !isDefined(self.nav_look)) bits = self keysFor(within(rel, 45));
`,`	else if(free && !aside && (!isDefined(self.nav_look) || isDefined(self.nav_glance))) { tight = (r < 20 || (self.nav_i > 0 && level.nav_r[self.nav_path[self.nav_i - 1]] < 20)); bits = self holdKeys(rel, tight); }
`);
rep(`// The keys only know eight directions.`,`// Forward, or forward and a sidestep, without flicking between them: the view does the fine steering.
holdKeys(rel, tight)
{
	most = 30; if(tight) most = 25; if(!isDefined(self.nav_key)) self.nav_key = 0;
	x = rel - self.nav_key; if(x > most || x < 0 - most) { self.nav_key = 0; if(rel > 22) self.nav_key = 45; if(rel < -22) self.nav_key = -45; }
	return walkBits(self.nav_key);
}
// The keys only know eight directions.`);
rep(`	now = getTime();
	if(now - self.nav_marktime >= 500)`,`	now = getTime(); if(now - self.cb_spawned < 1200) { self.nav_marktime = now; self.nav_mark = self.origin; } // the engine holds a new bot still for a second
	if(now - self.nav_marktime >= 500)`);
save();
open('_codbots.gsc');
rep(`			self.codbot_life = self.deaths;
`,`			self.codbot_life = self.deaths; self.cb_spawned = getTime();
`);
save();
// recorder: bots write their own line at the end of each think, people are written by the test script
open('_codbots_smooth.gsc','tests/smooth/maps/MP/gametypes/');
s=s.replace(/\t\/\/ The order in which[\s\S]*?\n\tlevel thread writer\(0\);[^\n]*\n/,`	// Bots write their own line right after thinking: tools/smoothtest.js adds that call to the test copy of the mod.
	level thread writer(); wait 13; logPrint("SM;measure;" + getTime() + "\\n");
`).replace('writer(second)','writer()').replace('p[i] note(); wait','if(!isDefined(p[i].codbot)) p[i] note(); wait');save();
open('smoothtest.js','tools/');
rep(`const show=`,`// a copy of the mod in which every bot reports after each think
function recording(base){const d='testenv/smooth_mod_'+(process.env.TAG||'now');const t=path.join(root,d);fs.rmSync(t,{recursive:true,force:true});fs.cpSync(path.join(root,base),t,{recursive:true});const f=path.join(t,'maps/MP/gametypes/_codbots.gsc');let s=fs.readFileSync(f,'latin1');const n=s.replace(/(self maps\\\\mp\\\\gametypes\\\\_codbots_fight::reset\\(\\);\\r?\\n\\tfor\\(;;\\)\\r?\\n\\t\\{\\r?\\n)(\\t\\twait 0\\.05;)/,'$1\\t\\tself maps\\\\mp\\\\gametypes\\\\_codbots_smooth::note();\\n$2');if(n===s)throw 'think loop not found';fs.writeFileSync(f,n,'latin1');return d}
const show=`);
rep(`if(require.main===module)Promise`,`const MODDIR=require.main===module?recording(process.env.BASE||'mod'):'';
if(require.main===module)Promise`);rep(`MOD:(process.env.BASE||'mod')+',tests`,`MOD:MODDIR+',tests`);
save();
