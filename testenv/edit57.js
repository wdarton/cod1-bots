const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_match.gsc',[
["	def(\"codbots_report\", \"0\");","	def(\"codbots_updates\", \"40\"); if(getCvar(\"codbots_fps_before\") == \"\") setCvar(\"codbots_fps_before\", getCvarInt(\"sv_fps\")); setRate();\n	def(\"codbots_report\", \"0\");"],
["	mv = getCvar(\"codbots_move_humans\");","	setRate();\n	mv = getCvar(\"codbots_move_humans\");"],
["problem(msg) { level.cb_problem[level.cb_problem.size] = msg; }",`problem(msg) { level.cb_problem[level.cb_problem.size] = msg; }
// How often a second the server moves everyone and tells the players about it. The game's own rate is 20; at 40 movement looks
// smoother. Other rates do not fit the game's scripts, which work in steps of 1/20 second. 0 or blank: the server's own sv_fps.
setRate()
{
	w = getCvar("codbots_updates"); own = (w == "" || w == "0"); if(own) w = getCvar("codbots_fps_before");
	if(!own && w != "20" && w != "40") { if(isDefined(level.cb_problem)) problem("codbots_updates '" + w + "' should be 40, 20, or 0 for the server's own sv_fps, so it stays at " + getCvarInt("sv_fps")); return; }
	if(w != "" && getCvar("sv_fps") != w) setCvar("sv_fps", w);
}`],
["tell(\"codbots_report 1      everything","tell(\"codbots_updates 40    how often a second players see everyone move: 40 is smoother, 20 is the game's own\"); tell(\"codbots_report 1      everything"]]);
ed('mod/codbots_example.cfg',[["// ---- in the console, during a match ----\n",`// ---- how smooth ----
set codbots_updates "40"                // how often a second the server moves everyone and tells the players. 40 looks
                                        // smoother, 20 is the game's own. 0 leaves your server's own sv_fps alone

// ---- in the console, during a match ----
`]]);
ed('tools/server.js',[["...(process.env.SV_FPS?['+set','sv_fps',process.env.SV_FPS]:[])","...(process.env.UPDATES?['+set','codbots_updates',process.env.UPDATES]:[])"]]);
