// CodBots: the one place that walking, fighting and the think loop ask about the objective of the mode being played.
// _codbots_hq.gsc knows Headquarters, _codbots_sd.gsc Search and Destroy. In the other modes there is no objective.
init()
{
	g = getCvar("g_gametype"); level.cb_rounds = (g == "sd" || g == "re"); // whoever dies is out until the next round
	maps\mp\gametypes\_codbots_hq::init();
	maps\mp\gametypes\_codbots_sd::init();
}
active() { return (level.hq_on || level.sd_on); }
newLife() { self maps\mp\gametypes\_codbots_hq::newLife(); self maps\mp\gametypes\_codbots_sd::newLife(); }
// Called every frame while nothing else is going on: has something changed?
check() { if(level.hq_on) self maps\mp\gametypes\_codbots_hq::check(); else if(level.sd_on) self maps\mp\gametypes\_codbots_sd::check(); }
// Where to next, or what to do here. False if there is nothing to do about an objective.
place() { if(level.hq_on) return self maps\mp\gametypes\_codbots_hq::place(); if(level.sd_on) return self maps\mp\gametypes\_codbots_sd::place(); return false; }
// Keeping still for a reason?
waits() { return (isDefined(self.hq_rest) || isDefined(self.sd_rest) || isDefined(self.sd_work)); }
// Has to stay where it is: fight from here, do not run off for cover or after someone, do not make room for others.
holds() { if(level.hq_on) return self maps\mp\gametypes\_codbots_hq::holds(); return isDefined(self.sd_work); }
// A step to the side must not lead away from it.
allows(to) { if(level.hq_on) return maps\mp\gametypes\_codbots_hq::allows(to); return true; }
// Is it worth going after someone who was last seen there?
worth(pos) { if(level.hq_on) return self maps\mp\gametypes\_codbots_hq::worth(pos); if(level.sd_on) return self maps\mp\gametypes\_codbots_sd::worth(pos); return true; }
// If not: how long to keep an eye on the place before getting on with things, in ms.
patience() { p = 1300 + self.s["tactics"] * 15; if(level.sd_on && self maps\mp\gametypes\_codbots_sd::hurried()) p = 500; return p; }
// How long someone who cannot get down from where they started keeps watch before giving up, in ms.
perchLimit() { if(level.hq_on) return 12000; if(level.cb_rounds && !(self lastOne())) return 100000000; if(level.cb_rounds) return 15000; return 45000; }
lastOne() { p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(p[i] != self && p[i].sessionstate == "playing" && p[i].pers["team"] == self.pers["team"]) return false; return true; }
