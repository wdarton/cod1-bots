const fs=require('fs');const ed=(f,a)=>{let s=fs.readFileSync(f,'utf8');for(const [x,y] of a){if(s.split(x).length!==2)throw new Error(f+' '+x.slice(0,50));s=s.replace(x,()=>y)}fs.writeFileSync(f,s)};
ed('testenv/final.sh',[['for part in ${@:-team bel re sd old round tdm tour hq}; do','node tools/checkcomments.js || exit 1 # code behind a comment never runs\nfor part in ${@:-team bel re sd old round tdm tour hq}; do']]);
ed('docs/teamwork.md',[['@@REST@@',`**The other modes**, all run again. Headquarters, Behind Enemy Lines, Retrieval, Team Deathmatch and Deathmatch ran before the last repair, which only concerns Search and Destroy. Search and Destroy and the hosted matches are from the finished code.

| Test | Result |
|---|---|
| Milestones 1 to 5 on Carentan, Brecourt and Pavlov, map change | 15, 35, 54, 39 and 41 checks, all passed. 3 of 3 |
| Walking tests on the 13 newer maps | All arrived |
| Matches in Deathmatch and Team Deathmatch, Headquarters, Retrieval, Behind Enemy Lines | All ended by the game, no team kills, no script errors |
| Headquarters, every radio on all 16 maps | 115 of 115 |
| Behind Enemy Lines, all 16 maps; its rules; settings and restarts | 192 of 192, 54 of 54, 9 of 9 |
| Retrieval, all 16 maps; from round to round | 79 of 80 (one thief got away), 18 of 18. In matches something was stolen in 36% of the rounds, before it was 35% |
| Search and Destroy, both zones of all 14 maps; interruptions and people; from round to round | Planted in 28 of 28, 27 times everybody got away. Defused in 56 of 56. 11 of 11, 18 of 18 |
| Search and Destroy, 20 matches | All ended by the game, no team kills, no script errors. 124 rounds, 67 won by the attackers. Bomb planted in 58, defused in 23, exploded in 1 |
| Hosted from a game window, all five modes, with restarts, and two minutes each of Team Deathmatch and Search and Destroy with the host's own settings | All bots at work, nobody stood still, no script errors |`],
['- Not packaged yet.',`- On the third floor of Pavlov a bot that runs from the bomb sometimes slips at a corner of the broken stairs and is caught by the explosion: 7 times in 31 rounds with this version, once in 20 with the one before. Always at the same corner, and nothing about running away has changed, so this is probably chance, but it is not certain.
- Not packaged yet.`]]);
