const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'utf8');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s)}
let p='docs/behind-enemy-lines.md',s=fs.readFileSync(p,'utf8');const i=s.indexOf('## Test results'),j=s.indexOf('## Found on the way');
s=s.slice(0,i)+`## Test results
Ten bots, of whom the game makes two or three the hunted, and 40 updates a second, unless it says otherwise. \`bash testenv/final.sh bel\` runs most of it. All on the finished code except the two rows marked *, which are from before the last small changes.

| Test | Result |
|---|---|
| Someone who is not a bot is hunted and stands still, three hunters, two places each (\`tools/beltest.js\`, case h), all 16 maps | Found 32 of 32 times, after 8 to 38 seconds, half of them within 25 |
| The same in the thickest bushes (b), and without markers on the compass (n), 3 maps each | Found every time; without markers they go looking |
| A hunted bot with nobody after it (e), all 16 maps | Hides and moves on to other places on all of them |
| It is hurt and somebody comes into view (e), three times on each map | Out of sight in 48 of 48 cases. In other runs up to three of 48 failed, always in open country |
| Changing sides, with 8 bots (r), all 16 maps | 150 changes, each on the right side with a weapon of that side, two to three seconds after the kill. The sides were always as large as the game wants them |
| The same with 2 and with 10 bots, without killcam, with \`scr_bel_respawndelay 4\`, at 20 updates * | 78 changes, all right |
| Adaptation follows the sides (a), 5 maps | 36 of 36 |
| The victim leaves the match right after dying, or is back at once (s), 3 maps | The killer takes their place all the same |
| Settings, restart, changing to this mode from Team Deathmatch and back (\`tools/belhost.js\`) | 9 of 9 |
| Full matches, five minutes, all 16 maps | 16 of 16 ended by the game, 1,124 kills, 1,080 changes of sides, no team kills, no script errors, no frozen bot |
| Nine minutes with 15 bots on Hurtgen, and three matches at 20 updates a second * | All ended by the game, no script errors, no frozen bot |
| How long one of the hunted lasts in these matches | 21 seconds on average, up to 108. Each takes 1.1 hunters along. When they just walked about as in Team Deathmatch it was 17 seconds and 0.9 (one-minute matches on all maps, twice) |
| Hosted from a game window, with a restart (\`tools/hosttest.js bel\`), and two minutes with the host's own settings | All bots at work after the restart, nobody stood still, no script errors |
| Menu of \`6 - Join a match\` | Mode 6 starts on Brecourt |
| Room left in the engine's table of script strings with 16 bots | 5,750 on Hurtgen, 12,500 on Carentan, as in the other modes |

**The other modes.** Two old faults in fights were fixed along the way, see below, so everything was run again.

| Test | Result |
|---|---|
| Matches in Deathmatch and Team Deathmatch, Headquarters, Search and Destroy, Retrieval | 32 of 32, 16 of 16, 14 of 14 and 16 of 16 ended by the game, no team kills, no script errors, no frozen bot |
| Headquarters, every radio on all 16 maps | 115 of 115 |
| Search and Destroy, both zones of all 14 maps; interruptions and people; from round to round | 83 of 84 (one bot did not get away from the explosion), 11 of 11, 18 of 18 |
| Retrieval, all 16 maps; from round to round | 64 of 64 apart from the chase after a thief, 18 of 18. The chase: 39 of 48 thieves stopped, with the previous version 40 of 48 |
| Carentan, Brecourt and Pavlov | Milestone 1 15 of 15, 2 34 of 34, 4 39 of 39, 5 41 of 41, map change 3 of 3. Milestone 3 53 of 54, the missed one (running from a grenade) was fine six times out of six when repeated |
| Walking tests on the 13 newer maps | All arrived, no falls, every ladder, 24 of 24 blocked ways. One cover spot on Ship missed once, fine six times out of six when repeated |

`+s.slice(j);fs.writeFileSync(p,s);
ed(p,[["When they get there and see nobody, they search around the place |","When they get there and see nobody, they search around the place, and look from sides where somebody there could be seen |"],
["AWE logs some 60 lines because the player has no side any more.","AWE logs some 60 lines because the player has no side any more. It happened in about one match in fifteen."],
["- Not packaged yet.\n","- Hunters look for you by the marker only. If you change place often, they come to where you were.\n- Once in the tests a bot on Hurtgen got caught in a gap between rocks and could not get out. After 40 seconds without moving a bot gives itself up and starts again.\n- Not packaged yet.\n"]]);
ed('docs/retrieval.md',[["had such a lead that nobody could get in front of them |","had such a lead that nobody could get in front of them. Over 48 more chases later the same day 39 were stopped |"]]);
