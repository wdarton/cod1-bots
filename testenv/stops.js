const {read}=require('../tools/smoothtest.js');
for(const m of ['mp_carentan','mp_brecourt','mp_pavlov']){const by=read(`testenv/smooth_before_${m}.log`);let halts={},n=0,run=0,short=0,bump=0,tot=0;const why={};
 for(const k in by){const T=by[k];let still=0,was=null;for(let i=1;i<T.length;i++){const v=Math.hypot(T[i].x-T[i-1].x,T[i].y-T[i-1].y)*20;tot++;if(v<40){if(!still)was=T[i];still++}else{if(still){const key=was.nav+'/'+was.mode;why[key]??={n:0,t:0,s:0};why[key].n++;why[key].t+=still/20;if(still<14)why[key].s++}still=0}
  if(T[i].nav==='moving'&&v<120)bump++}}
 console.log(m,'player-seconds',tot/20|0,'slow while moving',(bump/20).toFixed(0)+'s');for(const [k,x] of Object.entries(why).sort((a,b)=>b[1].t-a[1].t).slice(0,9))console.log('   halt in',k,x.n,'times, avg',(x.t/x.n).toFixed(1)+'s, under 0.7s:',x.s)}
