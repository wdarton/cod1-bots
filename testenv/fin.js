const fs=require('fs');let f='docs/milestone5-results.md',s=fs.readFileSync(f,'utf8');const r=(a,b)=>{if(!s.includes(a))throw f+' missing '+a.slice(0,60);s=s.replace(a,()=>b)};
r('RESULTS_HERE',`Two sets, both passing completely on the finished code.

**On test servers** (\`node tools/m5test.js\`, 39 checks, run four times in all):

| Check from the plan | Result |
|---|---|
| Fill to 8: one person and seven bots; a second person joins, six bots; they leave, seven again | PASS |
| Seven fixed bots: the second person makes nine | PASS |
| Two protected people against eight locked bots, the server's own balancing switched on: stays 8 v 2 and says why | PASS |
| Bots unlocked: becomes 5 v 5, both people stay where they were. With a limit of 2: 6 v 4 | PASS |
| The server's own balancing does not undo it, even when switched on again during the match | PASS |
| A locked bot moved by something else is brought back | PASS |
| Adding and removing by number, team, name and slot. People are never removed | PASS |
| Eight slots with two kept open: two people get in at the same moment, twice; all leave at once | PASS |
| Full server: a person cannot get in with nothing kept open, and can as soon as a bot is removed | PASS |
| Spectators do not count as players | PASS |
| Nine different mistakes in the settings are explained, and the list is empty once corrected | PASS |
| \`map_restart\`, map rotation through three maps and two modes, server started again: same number, same named bot, role and lock | PASS |

**With real game windows** (\`node tools/m5client.js\`):

| Check | Result |
|---|---|
| A guest types 14 different host commands, also through rcon, votes and chat: none has any effect. The same client with the server's rcon password can change settings | PASS |
| A real player joins, stays through a map change, quits: the bots make room and come back | PASS |
| A host types commands in the console of their own match and reads the answers there | PASS |

## Also fixed: jams on stairs
A repeated route test failed about one time in five on Pavlov's upper staircase. A bot sitting in cover there blocked the only way for its own team, and two bots meeting head-on both kept backing off. This was in the mod since milestone 2.
- Two bots that meet where only one fits: the one with the lower slot number goes first, the other steps aside and waits.
- An idle bot makes room for a teammate and then goes back to its place.
- A way a bot has slipped off twice is avoided for a minute, and a wedged bot no longer starts again from the same bad spot.

After the fix the Pavlov routes passed 16 times out of 16.

## Earlier milestones on the finished code
Milestones 1 (15 checks), 2 (33, twice) and 4 (39) pass. Milestone 3: 53 of 54; in one check a bot took too long to shoot an enemy after a teammate had moved out of the way. Twelve 12-bot matches ended normally with no script errors, no team kills and no frozen bots.`);fs.writeFileSync(f,s);
f='docs/milestone2-results.md';s=fs.readFileSync(f,'utf8');r('- Updated in milestone 4:','- Updated in milestone 5: bots step aside for each other on stairs and in doorways, see [milestone 5](milestone5-results.md).\n- Updated in milestone 4:');fs.writeFileSync(f,s);
f='tools/walktest.js';s=fs.readFileSync(f,'utf8');s=s.replace("/;player;/.test(l)","/;player/.test(l)");fs.writeFileSync(f,s);
