const fs=require('fs');let f='docs/teamwork.md',s=fs.readFileSync(f,'utf8').trimEnd();
const last="The rules are in `_codbots_team.gsc`. The game's own voice menus are used as they are, so people who join need nothing extra.";
if(!s.endsWith(last))throw new Error('end');
s+=`

## Test results
All 16 maps unless noted. A stand-in walks, looks and gives the orders like a person (\`node tools/teamtest.js\`).

| Test | Result |
|---|---|
| Call-outs | Somebody came to help in 56 of 60 cases. The place passed on was 50 units off in the middle, 152 at most. A bot far away never noticed anything. With \`codbots_teamwork 0\` nobody calls out and nobody comes |
| Orders | 154 of 160 the first time. The six misses are long or narrow ways that take more than the 40 seconds allowed, above all on Ship and Pavlov. Repeated on those five maps: 57 of 60 |
| Follow me | Worked on all 16 maps. Bots are within 700 units for half to nine tenths of the way, and catch up when you stop |
| Orders in Search and Destroy, Retrieval, Headquarters and Behind Enemy Lines, 3 maps each | All passed. In Retrieval on Stalingrad the attackers sometimes win the round before the test is through |
| In a real game window | The person is recognised, 4 of 4 bots follow and regroup, a bot answers "Yes Sir!" |
| Loose pairs | Together (within 800 units) for 77 to 100% of the time on 13 maps. On Bocage, Brecourt and Ship it varies between 39 and 83%. Longest standstill 8.5 seconds |

**Does it make bots stronger?** Against other bots, no. With teamwork on one side only, on all maps and both ways round, that side won about half of the fights (roughly 1,505 to 1,473). Two bots do see the same enemy more often (37% of the time, without teamwork 27 to 29%), and they bump into each other less (167 times, without teamwork 230). There was no team kill. So it changes how they move and that they come when somebody calls, not who wins.

@@REST@@

## Found on the way
- **A gap between rocks on Hurtgen** that a bot had once been caught in for good. It happened again twice. Bots no longer take that way (\`tools/nav/badlinks.json\`).
- **Bots stopped planting the bomb** while this was being built. A comment in the middle of a line had switched off the rest of it, which counts the attackers who are in position. Only the last full check showed it, and it never was in \`main\`. \`node tools/checkcomments.js\` now looks for code hidden like that, and \`testenv/final.sh\` begins with it.
- **Following somebody** works by going where they went, not by going to where they are. With places next to the person, bots ended up on the other side of hedges and walls.

## Known limits
- The game tells the script in which direction a person looks, but not how far up or down. "Move in!" and the like mean the first thing in that direction at about eye level.
- "Follow me!" reaches bots within 1,700 units. Those farther away hear nothing, so use "Squad, regroup!" for them.
- At ladders and narrow doors several followers get in each other's way for some seconds, most of all on Ship.
- Bots do not look after a wounded partner, cover each other when reloading, or plan an attack together.
- Not packaged yet.`;
fs.writeFileSync(f,s+'\n');
f='docs/behind-enemy-lines.md';let b=fs.readFileSync(f,'utf8');const o='After 40 seconds without moving a bot gives itself up and starts again.';if(b.split(o).length!==2)throw new Error('bel');fs.writeFileSync(f,b.replace(o,o+' Bots keep out of that gap since [Teamwork](teamwork.md).'));
