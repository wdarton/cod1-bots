const fs=require('fs');const f='tests/bushview/maps/MP/gametypes/_codbots_bushview.gsc';let s=fs.readFileSync(f,'latin1');const a="			shot(\"border_hidden 38/38\", (-1088,-496,16), (-1296,-1040,28));\n			break;\n";if(s.split(a).length!==2)throw 1;
s=s.replace(a,()=>a+`		case "mp_hurtgen": // firs
			shot("seen", (416,-208,-234), (96,-560,-194));
			shot("seen", (64,1568,-86), (288,1056,-233));
			shot("just_seen", (576,2640,-154), (192,2512,-60));
			shot("just_seen", (-1232,-3744,-211), (-1056,-3440,-174));
			shot("just_seen", (-2256,-624,69), (-2416,-1040,40));
			shot("just_hidden", (96,-1968,-129), (64,-1616,-252));
			shot("just_hidden", (-960,-3408,-170), (-1056,-4048,-245));
			shot("hidden", (192,-1008,-210), (288,-528,-205));
			shot("hidden", (336,-976,-204), (224,-432,-204));
			break;
		case "mp_bocage":
			shot("seen", (2592,8080,20), (2368,8304,70));
			shot("just_seen", (192,4240,21), (-256,4640,25));
			shot("just_seen", (-480,4096,36), (-816,3856,68));
			shot("just_hidden", (-1536,816,108), (-1120,896,107));
			shot("just_hidden", (2448,7552,112), (2592,8080,20));
			shot("hidden", (-1264,2096,92), (-1488,2288,50));
			break;
`);fs.writeFileSync(f,s,'latin1');
