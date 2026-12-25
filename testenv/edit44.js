const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["if(flags == 0 && !final && !(last && d < 60)) slide","if(flags == 0 && !final && !(last && d < 60 && self takenBy(t))) slide"],
["// Someone is in the way: pass them on one side,",`// Is someone standing right on this spot?
takenBy(t)
{
	pl = getEntArray("player", "classname"); for(i = 0; i < pl.size; i++) if(pl[i] != self && pl[i].sessionstate == "playing" && distance(pl[i].origin, t) < 26) return true;
	return false;
}
// Someone is in the way: pass them on one side,`]]);
