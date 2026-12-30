// CodBots: the one place that walking, fighting and the think loop ask about the objective of the mode being played.
// _codbots_hq.gsc knows Headquarters, _codbots_sd.gsc Search and Destroy, _codbots_re.gsc Retrieval,
// _codbots_bel.gsc Behind Enemy Lines. In the other modes there is no objective.
init()
{
	g = getCvar("g_gametype"); level.cb_rounds = (g == "sd" || g == "re"); // whoever dies is out until the next round
	maps\mp\gametypes\_codbots_hq::init();
	maps\mp\gametypes\_codbots_sd::init();
	maps\mp\gametypes\_codbots_re::init();
	maps\mp\gametypes\_codbots_bel::init();
	maps\mp\gametypes\_codbots_team::init();
}
active() { return (level.hq_on || level.sd_on || level.re_on || level.bel_on); }
// Is there somewhere to be: for the objective, because somebody on the team said so, or to keep with a partner?
leads() { return (active() || (level.tm_on && (isDefined(self.tm_order) || isDefined(self.tm_lead)))); }
// Something that matters more than going after somebody who is out of sight?
bound() { return (active() || self maps\mp\gametypes\_codbots_team::ordered()); }
newLife() { self maps\mp\gametypes\_codbots_team::newLife(); self maps\mp\gametypes\_codbots_hq::newLife(); self maps\mp\gametypes\_codbots_sd::newLife(); self maps\mp\gametypes\_codbots_re::newLife(); self maps\mp\gametypes\_codbots_bel::newLife(); }
// Called every frame while nothing else is going on: has something changed?
check() { if(self maps\mp\gametypes\_codbots_team::ordered()) { self maps\mp\gametypes\_codbots_team::check(); return; } if(level.hq_on) self maps\mp\gametypes\_codbots_hq::check(); else if(level.sd_on) self maps\mp\gametypes\_codbots_sd::check(); else if(level.re_on) self maps\mp\gametypes\_codbots_re::check(); else if(level.bel_on) self maps\mp\gametypes\_codbots_bel::check(); else if(isDefined(self.tm_lead)) self maps\mp\gametypes\_codbots_team::pairCheck(); }
// Where to next, or what to do here. False if there is nothing to do about an objective.
place() { if(self maps\mp\gametypes\_codbots_team::ordered()) return self maps\mp\gametypes\_codbots_team::place(); if(level.hq_on) return self maps\mp\gametypes\_codbots_hq::place(); if(level.sd_on) return self maps\mp\gametypes\_codbots_sd::place(); if(level.re_on) return self maps\mp\gametypes\_codbots_re::place(); if(level.bel_on) return self maps\mp\gametypes\_codbots_bel::place(); if(isDefined(self.tm_lead)) return self maps\mp\gametypes\_codbots_team::pair(); return false; }
// Keeping still for a reason?
waits() { return (isDefined(self.hq_rest) || isDefined(self.sd_rest) || isDefined(self.sd_work) || isDefined(self.re_rest) || isDefined(self.re_work) || isDefined(self.bel_rest) || isDefined(self.tm_rest)); }
// Has to stay where it is: fight from here, do not run off for cover or after someone, do not make room for others.
holds() { if(self maps\mp\gametypes\_codbots_team::ordered()) return false; if(level.hq_on) return self maps\mp\gametypes\_codbots_hq::holds(); return isDefined(self.sd_work); }
// A step to the side must not lead away from it.
allows(to) { if(level.hq_on) return maps\mp\gametypes\_codbots_hq::allows(to); return true; }
// Is it worth going after someone who was last seen there?
worth(pos) { if(self maps\mp\gametypes\_codbots_team::ordered()) return self maps\mp\gametypes\_codbots_team::worth(pos); if(level.hq_on) return self maps\mp\gametypes\_codbots_hq::worth(pos); if(level.sd_on) return self maps\mp\gametypes\_codbots_sd::worth(pos); if(level.re_on) return self maps\mp\gametypes\_codbots_re::worth(pos); if(level.bel_on) return self maps\mp\gametypes\_codbots_bel::worth(pos); return true; }
// If not: how long to keep an eye on the place before getting on with things, in ms.
patience() { p = 1300 + self.s["tactics"] * 15; if(self maps\mp\gametypes\_codbots_team::ordered()) return 500; if(level.sd_on && self maps\mp\gametypes\_codbots_sd::hurried()) p = 500; if(level.re_on && self maps\mp\gametypes\_codbots_re::hurried()) p = 500; return p; }
// Keep running although someone this far away is in view? Shooting goes on meanwhile.
runs(d) { return (level.re_on && self maps\mp\gametypes\_codbots_re::runs(d)); }
// Something to be done at once, with someone this far away in view? True if it has been done, or tried.
first(d) { if(level.bel_on) return self maps\mp\gametypes\_codbots_bel::first(d); return (level.re_on && self maps\mp\gametypes\_codbots_re::grabs(d)); }
// Running away, and not to be stopped by a noise or a memory?
flees() { return self maps\mp\gametypes\_codbots_bel::flees(); }
// On the way somewhere, and not to be held up by someone who was in view for a moment?
keepsOn() { return self maps\mp\gametypes\_codbots_bel::keepsOn(); }
// Lying in wait for whoever comes?
expects() { return self maps\mp\gametypes\_codbots_bel::expects(); }
// How much longer it takes to notice this one than somebody who runs about: 1 is no longer.
hiddenness(p) { return maps\mp\gametypes\_codbots_bel::hiddenness(p); }
// Behind cover, with nobody in view for this many ms: time to get away from there?
leaves(gone) { return self maps\mp\gametypes\_codbots_bel::leaves(gone); }
// Someone the game has made invulnerable for a moment, because they are about to change sides. They still wear our uniform.
turning(p) { return (level.cb_bel && isDefined(p.god) && p.god); }
// How long someone who cannot get down from where they started keeps watch before giving up, in ms.
perchLimit() { if(level.hq_on) return 12000; if(level.bel_on) { if(self maps\mp\gametypes\_codbots_bel::hunter()) return 15000; return 90000; } if(level.cb_rounds && !(self lastOne())) return 100000000; if(level.cb_rounds) return 15000; return 45000; }
lastOne() { p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(p[i] != self && p[i].sessionstate == "playing" && p[i].pers["team"] == self.pers["team"]) return false; return true; }
