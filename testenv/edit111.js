const fs=require('fs'),p='mod/maps/MP/gametypes/_codbots_bel.gsc';let s=fs.readFileSync(p,'latin1');
const a="	n = 0;\n	for(;;)\n	{\n		p = getEntArray";if(s.split(a).length!==2)throw 1;
s=s.replace(a,"	// This mode has other names for the weapon menus. AWE's choice of a second weapon does not know them and opens no menu here at all.\n	while(!isDefined(game[\"menu_weapon_axis_only\"])) wait 0.05; game[\"menu_weapon_axis\"] = game[\"menu_weapon_axis_only\"]; game[\"menu_weapon_allies\"] = game[\"menu_weapon_allies_only\"];\n	for(;;)\n	{\n		p = getEntArray");
fs.writeFileSync(p,s,'latin1');
