const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[["wrap(a) { while(a > 180)",`// The movement keys closest to a direction relative to the view. Positive angles are to the left.
walkBits(rel)
{
	if(rel > 157 || rel < -157) return 131072;
	if(rel > 112) return 131072 + 524288; if(rel < -112) return 131072 + 262144;
	if(rel > 67) return 524288; if(rel < -67) return 262144;
	if(rel > 22) return 65536 + 524288; if(rel < -22) return 65536 + 262144;
	return 65536;
}
wrap(a) { while(a > 180)`]]);
ed('tools/smoothtest.js',[["const [t,n,x,y,z,yaw,bits]=f.map(Number);const q={t,x,y,z,yaw,bits,","const [t,n,x,y,z,yaw]=f.map(Number),[bits,go,side]=f[6].split(' ').map(Number),ax=v=>[0,127,-127,0][v&3],fw=go??ax(bits>>16),rt=side??ax(bits>>18);const q={t,x,y,z,yaw,bits,fw,rt,pace:Math.max(Math.abs(fw),Math.abs(rt))/127,"],
["const k=q=>q.bits>>16&15;if(k(c)!==k(b))s.keys++;if(k(b)&&!k(c))s.taps++;","if(Math.abs(c.pace-b.pace)>.3)s.keys++;if(b.pace&&!c.pace)s.taps++;"],
["movement keys changed ${(s.keys/S).toFixed(2)}/s, let go","sudden changes of pace ${(s.keys/S).toFixed(2)}/s, stopped pushing"]]);
ed('testenv/dips.js',[["const K=[T[i-2],T[i-1],T[i]].map(q=>q.bits>>16&15);const why=K.slice(0,2).some(k=>!k)?'key let go':K.slice(0,2).some(k=>(k&3)===2)?'pulled back':","const K=[T[i-2],T[i-1]];const why=K.some(q=>!q.pace)?'key let go':K.some(q=>q.pace<.95)?'slowed on purpose':K.some(q=>q.fw<=0||Math.abs(q.rt)>Math.abs(q.fw))?'sideways or back':"]]);
ed('testenv/seg.js',[["'key',((b.bits>>16)&63).toString(16).padStart(2)","'go',String(b.fw).padStart(4),String(b.rt).padStart(4),((b.bits>>20)&3)?'jump':'    '"]]);
