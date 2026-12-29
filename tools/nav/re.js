// node tools/nav/re.js <map...> : what bots need to know about Retrieval: the objects, where they have to be taken, and the ways between
// Reads the waypoints from the route data, so run it again whenever tools/nav/build.js has changed that.
// Writes mod/maps/MP/gametypes/_codbots_re_<map>.gsc
const fs=require('fs'),{prepare,moved,originOf,Heap,CELL,load}=require('./places.js');
const MODES=['re','retrieval']; // what re.gsc leaves in the map; the other modes take it out, so the route data knows nothing of it
const GONE={mp_ship:['rail']}; // what the map's own script takes away in Retrieval: on Ship the rail in front of the gangway down to the boat
const REACH=[84,98]; // from the eye to the object. Tried in the game: the use key works up to about 100 units away, as long as nothing is in between
// Furniture that is not in the map data stands between these places and the object. Found with CASES=t node tools/retest.js
const NOT={mp_neuville:p=>p[0]>-14640}; // from the east
const vec=e=>e.origin.split(' ').map(Number);
// Each object names its starting places, its trigger and its goal. In all maps of the game there is one starting place each.
function objects(w){return w.ents.filter(e=>e.targetname==='retrieval_objective').map(e=>{const T=w.ents.filter(t=>t.targetname===e.target),g=T.find(t=>t.classname==='trigger_multiple'),m=w.models[+g.model.slice(1)],o=originOf(g);
  return{name:e.script_objective_name,at:T.filter(t=>t.classname==='mp_retrieval_objective').map(vec),goal:{o,min:m.min.map((v,k)=>v+o[k]),max:m.max.map((v,k)=>v+o[k]),brushes:w.brushes.slice(m.n[4],m.n[4]+m.n[5]).map(b=>moved(b,o))}}})}
function make(map){
  const w0=load(`reference/bsp/${map}.bsp`),O=objects(w0);if(!O.length)return `${map}: no objects, the game does not offer Retrieval here`;if(O.some(q=>q.at.length!==1))throw Error(map+': an object with several starting places');
  const X=prepare(map,MODES,/retrieval_spawn/,w0,GONE[map]),{N,W,W0,L,K,Q,things,shut,hits,to,from,wc,extra,P,up,d3,clear,closest,bits,spread,back,join,lanes,straight,lost,all,starts,bad,off,mended,usable,within,pick,around,t0,f}=X;
  const out=[],say=[],site=(n,o,S,more,not=()=>false)=>{const{dist,next}=spread(S.map(s=>s.i),back),mid=S.reduce((s,q)=>s.map((v,k)=>v+P(q.i)[k]/S.length),[0,0,0]),own=off.map(o=>Math.min(...S.map(s=>o.get(s.i)??1e9)));const{V,blind,G}=around(S,dist,next,mid,own,more,not);const seen=G.length;if(G.length<8)doors(S,dist,next,more,mid,own,V,G,not);
    if(n>=O.length)G.splice(0,G.length,...G.filter(q=>q.w<W0)); // not on a way that leads nowhere but to the goal, such as the gangway of Ship: the carrier has to get past
    out.push(`t(${n},(${o.join()}));`,...S.map(s=>`i(${n},(${f(P(s.i))}),${s.w});`),...G.map(q=>`o(${n},(${f(P(q.i))}),${N[q.i].full},${N[q.i].low},${q.w},${q.k.join()});`),...V.map(v=>`v(${n},(${f(v.p)}),${v.n.join()});`));
    return `${G.length} around it (${seen<G.length?G.length-seen+' of them watch the ways in, ':''}${G.filter(q=>q.k[0]<0).length} on the allied side, ${G.filter(q=>q.k[1]<0).length} on the axis side), ${V.length} ways in, unseen from ${blind.join('+')} of ${starts.map(s=>s.length).join('+')} starts, walk ${own.map(Math.round).join(' / ')}`};
  // Some objects lie in a room, where hardly any place around has them in view. Then keep an eye on the ways in instead.
  const doors=(S,dist,next,more,mid,own,V,G,not)=>{const{lane,inLane}=lanes(next,[...starts.flat(),...more]),L=[...lane].filter(i=>dist.get(i)>120&&dist.get(i)<750),pool=[];
    for(const s of[...starts.flat(),...more]){let n=s;while(next.has(n)&&dist.get(n)>330)n=next.get(n);if(dist.get(n)<=345&&!V.some(v=>d3(v.p,up(n,45))<170))V.push({p:up(n,45),n:[starts[0].includes(s)?1:0,starts[1].includes(s)?1:0]})}
    for(const[i,d]of dist){if(d>800||!N[i].main||N[i].crouch||inLane(i)||not(i)||d3(P(i),mid)<70)continue;const c=bits(N[i]);if(c>6)continue;pool.push([Math.min(c,4)*0.8+(N[i].wall?0.4:0)-Math.abs(d-350)/500+(i%11)*0.02,i])}pool.sort((a,b)=>b[0]-a[0]);
    for(const[,i]of pool){if(G.length>=12)break;if(G.some(q=>d3(P(q.i),P(i))<110))continue;const eye=up(i,58);if(!L.some(l=>{const d=d3(P(l),P(i));return d>140&&d<650&&l%3===0&&clear(eye,up(l,42))}))continue;const w=closest(i);if(w>=0)G.push({i,w,k:off.map((o,t)=>Math.max(-999,Math.min(999,Math.round((o.get(i)??1e9)-own[t]))))})}};
  const best=i=>Math.min(bits(N[i]),5)*0.6+(N[i].wall?0.5:0)+(i%7)*0.01;
  // Nobody but the carrier should stand in the goal: the game's trigger notices only one player at a time, and as long as that is somebody else the object does not count as delivered
  const inGoal=(z,i)=>{const p=P(i);return p[0]>z.min[0]-28&&p[0]<z.max[0]+28&&p[1]>z.min[1]-28&&p[1]<z.max[1]+28&&p[2]<z.max[2]+10&&p[2]>z.min[2]-80};
  // 1. where to stand to pick each object up
  const home=O.map(q=>{const b=q.at[0],all=N.map((n,i)=>i).filter(i=>N[i].main&&!NOT[map]?.(P(i))&&d3(up(i,N[i].crouch?40:60),b)<REACH[1]&&clear(up(i,N[i].crouch?38:58),[b[0],b[1],b[2]+6])),near=all.filter(i=>d3(up(i,N[i].crouch?40:60),b)<REACH[0]),cand=near.length>2?near:all,flat=i=>Math.hypot(P(i)[0]-b[0],P(i)[1]-b[1]);
    return{cand,S:pick(cand,i=>best(i)*0.5-(N[i].crouch?4:0)-Math.abs(flat(i)-34)/20,[36,24],8)}});
  // 2. where to take it. Two objects may have goals in the same spot, each with a trigger of its own: stand where both are
  const goals=[];O.forEach((q,k)=>{let g=goals.find(g=>d3(g.o,q.goal.o)<70);if(!g)goals.push(g={o:q.goal.o,of:[],cells:null});g.of.push(k);const c=within(q.goal);g.cells=g.cells?g.cells.filter(i=>c.includes(i)):c;q.g=O.length+goals.indexOf(g)});
  for(const g of goals){const C=g.cells.filter(i=>!N[i].crouch);g.S=pick(C,best,[70,40],7);
    if(!g.S.length&&C.length){const b=C.reduce((a,c)=>N[c].wall>N[a].wall?c:a);if(join(b))say.push('  the goal could not be joined');g.S=pick(C,best,[70,40],7)}}
  if(home.some(h=>!h.S.length)||goals.some(g=>!g.S.length))return `${map}: NO PLACE to pick up from or to take it to, ${home.map(h=>h.cand.length)} / ${goals.map(g=>g.cells.length)} cells`;
  O.forEach((q,k)=>say.push(`  ${q.name}: ${home[k].S.length} places to pick it up from, ${site(k,q.at[0],home[k].S,home.filter((_,j)=>j!==k).map(h=>h.S[0].i))}`));
  goals.forEach((g,n)=>say.push(`  goal: ${g.S.length} places in it, ${site(O.length+n,g.o,g.S,g.of.map(k=>home[k].S[0].i),i=>g.of.some(k=>inGoal(O[k].goal,i)))}`));
  // 3. the ways from the object to the goal. Bots differ in which streets they like (see search in _codbots_nav.gsc), so take a good number of them and see where most come past
  const cost=new Map(L.map(l=>[l[0]+','+l[1],l[2]]));for(const e of extra){const m=/^e\((\d+),(\d+),(\d+),/.exec(e);if(m)cost.set(m[1]+','+m[2],+m[3])}
  let seed=1;const rnd=()=>{seed=(seed*16807)%2147483647;return seed/2147483647};
  const path=(a,ends)=>{const taste=[...Array(16)].map(()=>1+rnd()*0.35),G=new Map([[a,0]]),from=new Map(),h=new Heap();h.push(0,a);while(h.n){const[k,n]=h.pop();if(ends.has(n)){const p=[n];while(from.has(p[0]))p.unshift(from.get(p[0]));return p}if(k>G.get(n))continue;for(const m of to[n]){const c=k+(cost.get(n+','+m)??1e4)*taste[n%16];if(c<(G.get(m)??1e9)){G.set(m,c);from.set(m,n);h.push(c,m)}}}return null};
  O.forEach((q,k)=>{const ends=new Set(goals[q.g-O.length].S.map(s=>s.w)),R=[];for(let r=0;r<40;r++){const p=path(home[k].S[r%home[k].S.length].w,ends);if(p)R.push(p)}
    if(!R.length){say.push(`  ${q.name}: NO WAY to the goal`);return}
    const seen=new Map();let len=0;for(const p of R){let d=0;p.forEach((n,i)=>{if(i)d+=d3(W[p[i-1]],W[n]);const s=seen.get(n)||[0,0];s[0]++;s[1]+=d;seen.set(n,s)});len+=d/R.length}
    const T=[];for(let d=450;d<len-300;d+=500){const c=[...seen].map(([n,s])=>({n,share:s[0]/R.length,d:s[1]/s[0]})).filter(c=>Math.abs(c.d-d)<250&&wc[c.n]>=0&&c.share>=0.3&&!T.some(t=>Math.abs(t.d-c.d)<330)).sort((a,b)=>b.share-a.share||Math.abs(a.d-d)-Math.abs(b.d-d))[0];if(c)T.push(c)}
    // most maps need no more than eight; keep the ones most come past, spread over the way
    while(T.length>8){let w=0,ws=1e9;T.forEach((t,i)=>{const gap=(T[i+1]?.d??len)-(T[i-1]?.d??0),s=t.share*1000+gap*0.4;if(s<ws){ws=s;w=i}});T.splice(w,1)}
    out.push(`g(${k},${q.g},${Math.round(len)});`);let spots=0;
    T.forEach((t,s)=>{const c=[{i:wc[t.n],w:t.n}],{dist,next}=spread([wc[t.n]],back),{G}=around(c,dist,next,W[t.n],off.map(()=>0),[home[k].S[0].i]);
      // where whoever carries it comes from: some 250 units before, on one of the ways that lead past here
      const p=R.find(p=>p.includes(t.n)),at=p.indexOf(t.n);let b=at,d=0;while(b>0&&d<250){d+=d3(W[p[b]],W[p[b-1]]);b--}
      out.push(`y(${k},(${f(W[t.n])}),${t.n},${Math.round(t.d)},${Math.round(t.share*100)},(${f(W[p[b]])}));`,...G.slice(0,5).map(q=>`m(${k},${s},(${f(P(q.i))}),${N[q.i].full},${N[q.i].low},${q.w});`));spots+=Math.min(5,G.length)});
    say.push(`  ${q.name} to the goal: ${Math.round(len)} units, ${T.length} places most come past (${T.map(t=>Math.round(t.d)+':'+Math.round(t.share*100)+'%').join(' ')}), ${spots} to wait for them`)});
  const reach=home.map(h=>{const seen=new Set([h.S[0].w]),q=[...seen];for(let i=0;i<q.length;i++)for(const m of from[q[i]])if(!seen.has(m)){seen.add(m);q.push(m)}return seen});
  const none=starts.map(S=>S.filter(i=>{const w=closest(i);return w<0||reach.some(r=>!r.has(w))}).length);
  out.unshift(...extra);for(const[a,b]of shut)out.push(`b(${a},${b});`);
  const gone=new Set(lost);K.forEach((k,i)=>{if(gone.has(k[5])||hits(W[k[5]],k.slice(0,3))||hits(k.slice(0,3),k.slice(0,3)))out.push(`c(${i});`)});Q.forEach((w,i)=>{if(gone.has(w))out.push(`p(${i});`)});
  const lines=[`// Generated by tools/nav/re.js from ${map}.bsp and the route data. Do not edit.`,'// t = objective: first the objects where they start, then the goals; i = place to pick it up from, or inside the goal (closest waypoint),',
   '// o = place around it to watch from (solid sides standing / crouching, closest waypoint, how much farther than the objective from the allied / axis start),','// v = where people on their way to it come into view (how many of the allied / axis starting points lead past there),',
   '// g = object, its goal, length of the way there, y = where most come past on that way (closest waypoint, how far along, how many of a hundred, where they come from), m = place to wait for them there,',
   '// w, e = waypoints and links that only this mode needs, b = link that is blocked in this mode, c = cover spot, p = patrol point that is no use in it.','main()','{',`	if(!maps\\mp\\gametypes\\_codbots_re::fits(${W0})) return; // waypoints the numbers below refer to`];
  const parts=Math.ceil(out.length/120);for(let k=0;k<parts;k++)lines.push(`	part${k}(); wait 0.05;`);lines.push('}');for(let k=0;k<parts;k++){lines.push(`part${k}()`,'{');const s=out.slice(k*120,k*120+120);for(let j=0;j<s.length;j+=4)lines.push('	'+s.slice(j,j+4).join(' '));lines.push('}')}
  const M='maps\\mp\\gametypes\\_codbots_re::',Z='maps\\mp\\gametypes\\_codbots_sd::';lines.push(`t(n, o) { ${M}addSite(n, o); }`,`i(n, o, w) { ${M}addNear(n, o, w); }`,`o(n, o, full, low, w, a, x) { ${M}addAround(n, o, full, low, w, a, x); }`,`v(n, p, a, x) { ${M}addView(n, p, a, x); }`,`g(k, n, len) { ${M}addGoal(k, n, len); }`,`y(k, o, w, d, share, b) { ${M}addPass(k, o, w, d, share, b); }`,`m(k, s, o, full, low, w) { ${M}addWait(k, s, o, full, low, w); }`,
   ...(extra.length?['w(o, r) { maps\\mp\\gametypes\\_codbots_nav::addWaypoint(o, r); }','e(a, b, c, f) { maps\\mp\\gametypes\\_codbots_nav::addLink(a, b, c, f); }']:[]),...(shut.length?[`b(a, b) { ${Z}shutLink(a, b); }`]:[]),...(out.some(l=>/^c\(/.test(l))?[`c(i) { level.nav_cover[i]["full"] = 0; level.nav_cover[i]["low"] = 0; }`]:[]),...(out.some(l=>/^p\(/.test(l))?[`p(i) { ${Z}dropPoint(i); }`]:[]));
  fs.writeFileSync(`mod/maps/MP/gametypes/_codbots_re_${map}.gsc`,lines.join('\n')+'\n');
  return `${map}: ${things.length} solid objects of this mode, ${shut.length} links blocked by them, ${mended} ways round them added (${W.length-W0} waypoints), ${lost.length} waypoints cut off, ${bad.length} of ${all.length} starting points off the map data, ${none.join('+')} without a way to an object, ${Date.now()-t0} ms\n`+say.join('\n')}
module.exports={objects};
if(require.main===module)for(const m of process.argv.slice(2))console.log(make(m));
