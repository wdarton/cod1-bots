const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'utf8');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s)}
ed('tools/nav/foliage.js',[["  if(o.iou<0.75){let bl=null;",`  // firs and pines: round, wide at the bottom, narrow at the top. lean holds how wide the top is, as a share of the bottom
  if(o.iou<0.8){let bt=null;for(let k=0;k<=0.91;k+=0.1){let A=0,B=0,I=0;for(let i=0;i<1200;i++){const u=[0,1,2].map(()=>rnd()*2.2-1.1),p=[o.cx+(u[0]*o.h[0])*o.c-(u[1]*o.h[1])*o.s,o.cy+(u[0]*o.h[0])*o.s+(u[1]*o.h[1])*o.c,o.cz+u[2]*o.h[2]],t=test(p),b=Math.abs(u[2])<=1&&Math.hypot(u[0],u[1])<=(1+k)/2-(1-k)/2*u[2];A+=t;B+=b;I+=t&&b}const q=I/(A+B-I||1);if(!bt||q>bt.q)bt={q,k}}if(bt.q>o.iou+0.05)return{...o,lean:bt.k,type:3,iou:bt.q}}
  if(o.iou<0.75){let bl=null;`],["shape (1 rounded, 2 box)","shape (1 rounded, 2 box, 3 like a fir, lean is then the width of its top)"]]);
let f='mod/maps/MP/gametypes/_codbots_sight.gsc',s=fs.readFileSync(f,'latin1');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(a.slice(0,60));s=s.replace(a,()=>b)};
one("	lo = 0; hi = 1;\n	if(level.fo_t[n] == 1)",`	lo = 0; hi = 1;
	if(level.fo_t[n] == 3) // a fir: r[2] is how wide the top is, compared with the bottom
	{
		px = (x * r[0] + y * r[1]) / h[0]; dx = (d[0] * r[0] + d[1] * r[1]) / h[0];
		if(dz > 0.0001 || dz < -0.0001) { u = (-1 - pz) / dz; v = (1 - pz) / dz; if(u > v) { w = u; u = v; v = w; } if(u > lo) lo = u; if(v < hi) hi = v; } else if(pz > 1 || pz < -1) return 0;
		q = dx * dx + dy * dy; if(q > 0.000001) { m = px * dx + py * dy; w = m * m - q * (px * px + py * py - 1); if(w <= 0) return 0; w = root(w); u = (0 - m - w) / q; v = (w - m) / q; if(u > lo) lo = u; if(v < hi) hi = v; } else if(px * px + py * py > 1) return 0;
		if(hi <= lo) return 0; w = 0;
		for(i = 0; i < 6; i++) { k = lo + (hi - lo) * (i + 0.5) / 6; x = px + dx * k; y = py + dy * k; z = pz + dz * k; m = (1 + r[2]) * 0.5 - (1 - r[2]) * 0.5 * z; q = x * x + y * y; if(m > 0 && q < m * m) w = w + 1 - q / (m * m); }
		return (hi - lo) * w / 6;
	}
	if(level.fo_t[n] == 1)`);
one("shape 1 rounded / 2 box,","shape 1 rounded / 2 box / 3 fir,");
const maps=fs.readdirSync('mod/maps/MP/gametypes').map(f=>f.match(/^_codbots_nav_(mp_\w+)\.gsc$/)).filter(Boolean).map(m=>m[1]).sort(),L=m=>`		case "${m}": maps\\mp\\gametypes\\_codbots_foliage_${m}::main(); break;\n`;one(['mp_carentan','mp_brecourt','mp_pavlov'].map(L).join(''),maps.map(L).join(''));fs.writeFileSync(f,s,'latin1');
