// How far does a runner stray from a smooth curve through a third of a second either side? Position in units, view in degrees.
const {read,wrap}=require('../tools/smoothtest.js');
function resid(y){const n=y.length,m=(n-1)/2;let s0=0,s2=0,s4=0,a=0,b=0,c=0;for(let i=0;i<n;i++){const x=i-m;s0++;s2+=x*x;s4+=x**4;a+=y[i];b+=x*y[i];c+=x*x*y[i]}const d=s0*s4-s2*s2;return y[m]-(s4*a-s2*c)/d}
for(const m of (process.env.M||'mp_carentan,mp_brecourt,mp_pavlov').split(','))for(const t of process.argv.slice(2)){const by=read(`testenv/smooth_${t}_${m}.log`);let n=0,P=0,Y=0,big=0,D=0,yb=0,E=0;
 for(const k in by){const T=by[k];for(let i=4;i<T.length-3;i++){const w=T.slice(i-3,i+4);if(w[6].t-w[0].t!==300||w.some(q=>q.nav!=='moving'))continue;const v=Math.hypot(T[i].x-T[i-1].x,T[i].y-T[i-1].y);if(v>16||w.some((q,j)=>j&&Math.hypot(q.x-w[j-1].x,q.y-w[j-1].y)>16))continue;
  const r=Math.hypot(resid(w.map(q=>q.x)),resid(w.map(q=>q.y)));let y0=w[0].yaw,u=0;const Yw=w.map((q,j)=>j?(u+=wrap(q.yaw-w[j-1].yaw)):0);const y=Math.abs(resid(Yw));
  // what another player's game draws: position plus a frame of speed (this frame's step stands in for the speed)
  const e=w.map((q,j)=>{const z=T[i-3+j-1];return [2*q.x-z.x,2*q.y-z.y]});const re=Math.hypot(resid(e.map(q=>q[0])),resid(e.map(q=>q[1])));
  n++;P+=r*r;Y+=y*y;E+=re*re;if(r>1)big++;if(y>4)yb++;}}
 console.log(m.padEnd(12),t.padEnd(8),'path wobble',Math.sqrt(P/n).toFixed(2),'units, as drawn',Math.sqrt(E/n).toFixed(2),', over 1 unit',(100*big/n).toFixed(1)+'% | view jerk',Math.sqrt(Y/n).toFixed(2),'deg, over 4 deg',(100*yb/n).toFixed(1)+'%')}
