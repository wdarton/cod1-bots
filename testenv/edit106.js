const fs=require('fs');const f='docs/milestone6-maps.md';let s=fs.readFileSync(f,'utf8');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a.slice(0,60));s=s.replace(a,()=>b)};
one("RESULTS\n",`On the finished code, all 13 maps, 40 updates a second:

| Test | Result |
|---|---|
| Ten bots per map walk to random places for 45 seconds (\`tools/walktest.js\`) | 266 arrivals, none failed. They were caught on something 56 times in all and freed themselves |
| Set routes: across the map, to the highest and the lowest place and back; four bots per map take cover (\`tools/m2test.js\`) | 154 of 154 |
| The usual way blocked by a player | 24 of 24 |
| 18 bots per map take cover | 230 of 234. Two had their spot taken or were seen past its edge, one could not get onto a railway wagon, now left out; one found nothing |
| Every ladder up and down (\`tools/laddertest.js\`) | 58 of 58. On Ship three of them were not needed, because there is a quicker way |
| Every single link of the route data, 26,637 of them (\`tools/linktest.js\`) | 199 failed three times running. 138 were taken out, 61 stay as a last resort where there is no other way |
| Full matches, five against five, both modes (\`tools/matchtest.js\`) | 26 of 26 ended by the game, 462 kills, no frozen bot, no team kills |
| Bushes: bots do not notice someone standing behind one (\`tools/m3test.js bush\`) | 0 of 14 noticed. On Chateau, POW Camp, Railyard and Rocket the test found no suitable place, so those rest on the shapes and pictures alone |
| 20 updates a second | Ladders 54 of 54 (Ship: four not needed), walking works; see below |

Carentan, Brecourt and Pavlov on the same scripts: milestone 1 15 of 15, 2 35 of 35, 3 54 of 54, 4 39 of 39, 5 41 of 41. Their map data is unchanged.
LONG
`);
one("Checked with a real client at borderline spots on Hurtgen and Rocket (`node tools/bushview.js <map>`):\n- Whoever the bots' rule called visible was visible in the picture, and whoever it called hidden was hidden, apart from two spots out of 14. In one the bot saw someone from between the branches of a fir; that is corrected. In the other a person saw someone whom the bot missed.\n",
"Checked with a real client at places where the bots' rule only just says \"visible\", eight per map (`node tools/bushedges.js`, then `AUTO=1 node tools/bushview.js <map>`):\n- On Bocage, Neuville and Hurtgen a person saw nobody at five of the eight. Leaves and twigs are drawn well beyond their shapes there. Bots on these maps now need half as much green to lose sight of someone, and repeated pictures agree.\n- On Rocket, Chateau and Dawnville, and again on Carentan and Brecourt, the rule was right as it was, except when a bot looked out from between the branches of a fir. That is corrected.\n- Some doubtful spots remain on every map, a face between leaves or the edge of a bush.\n");
one("- 21 of the 72 ladders are used.","- 29 of the 73 ladders are used.");
one("Hurtgen, the largest map, first exceeded it. With 16 bots there is now room for about ROOM more there.","Hurtgen, the largest map, first exceeded it. With 16 bots there is now room for about ROOM more there, on Carentan for about 12,700.");
fs.writeFileSync(f,s);
