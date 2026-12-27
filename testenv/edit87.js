const fs=require('fs');const f='tests/bushview/maps/MP/gametypes/_codbots_bushview.gsc';let s=fs.readFileSync(f,'latin1');const a="			shot(\"hidden\", (336,-976,-204), (224,-432,-204));\n			break;\n";if(s.split(a).length!==2)throw 1;
s=s.replace(a,()=>`			shot("hidden", (336,-976,-204), (224,-432,-204));
			shot("fog 58%", (3184,-1440,70), (544,-2688,-77)); // of the distance where fog hides everything
			shot("fog 66%", (544,-2688,-77), (656,608,-292));
			shot("fog 73%", (368,-2096,-78), (1344,1440,-244));
			shot("fog 78%", (3824,-432,-7), (-32,-1168,-243));
			shot("fog 87%", (-2112,-1392,115), (816,-4640,-103));
			break;
		case "mp_rocket":
			shot("just_seen", (12544,6240,406), (12352,6048,438));
			shot("just_seen", (7616,-16,473), (7936,-496,296));
			shot("just_hidden", (8752,2992,655), (9008,3440,335));
			shot("just_hidden", (8640,6256,484), (9024,5888,364));
			shot("hidden", (8736,3872,426), (8656,3184,455));
			shot("fog 55%", (11680,4144,397), (12112,6624,406));
			shot("fog 63%", (9408,4480,306), (10768,6960,544));
			shot("fog 74%", (12208,6960,500), (9424,5136,371));
			shot("fog 83%", (12064,6464,404), (8352,5856,450));
			shot("fog 87%", (10016,3888,277), (10048,-48,251));
			break;
`);fs.writeFileSync(f,s,'latin1');
