// Can a person stand where the test's stand-in planted the bomb on Rocket, zone B? Cells of 16 units on which a player fits, around it
const {prepare,load,CELL}=require('../tools/nav/places.js');const w0=load('reference/bsp/mp_rocket.bsp');
const {N,P}=prepare('mp_rocket',['sd','bombzone','blocker'],/searchanddestroy_spawn/,w0);
for(let y=5904;y>=5616;y-=16){let l=String(y)+' ';for(let x=10560;x<=10800;x+=16){const n=N.find((n,i)=>{const p=P(i);return Math.abs(p[0]-x)<1&&Math.abs(p[1]-y)<1&&p[2]>60&&p[2]<130});l+=n?(n.main?'o':'.'):' '}console.log(l+'|')}
for(const b of [[10676,5767],[10660,5747],[10714,5765],[10670,5737],[10710,5767],[10722,5767],[10730,5680]]){let best=1e9;for(let i=0;i<N.length;i++){const p=P(i);if(p[2]>60&&p[2]<130&&N[i].main)best=Math.min(best,Math.hypot(p[0]-b[0],p[1]-b[1]))}console.log(b.join(),'closest place where a person can stand:',Math.round(best))}
