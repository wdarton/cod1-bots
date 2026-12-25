const fs=require('fs');let f='tools/nav/build.js',s=fs.readFileSync(f,'utf8');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once: '+a.slice(0,90);s=s.replace(a,()=>b)};
rep(`calls.push(\`d(\${i},\${b},\${R(v)});\`)}}));
`,`calls.push(\`d(\${i},\${b},\${R(v)});\`)}}));
// links that squeeze past something although there is room at both ends: no cutting corners there
let slim=0;W.forEach((w,i)=>w.to.forEach((e,b)=>{if(e.f||rad(N[w.n])<20||rad(N[W[b].n])<20)return;const c=cells(w.n,W[b].n);if(!c||c.some(n=>N[n].wall<2)){slim++;calls.push(\`n(\${i},\${b});\`)}}));console.log(map+': '+slim+' narrow links between open places');
`);
rep("`d(a, b, z) { ${NAV}addDip(a, b, z); }`,","`d(a, b, z) { ${NAV}addDip(a, b, z); }`,`n(a, b) { ${NAV}addNarrow(a, b); }`,");
rep(`// d = how far the ground dips below a link, g =`,`// d = how far the ground dips below a link, n = link that is narrower than its ends, g =`);
fs.writeFileSync(f,s);
f='mod/maps/MP/gametypes/_codbots_nav.gsc';s=fs.readFileSync(f,'latin1');
rep(`addPoint(w, k) {`,`addNarrow(a, b) { level.nav_slim[a + "_" + b] = true; }
addPoint(w, k) {`);
rep(`level.nav_dip = [];`,`level.nav_dip = []; level.nav_slim = [];`);
rep(`	tight = (r < 20 || flags > 0 || final || (self.nav_i > 0 && level.nav_r[self.nav_path[self.nav_i - 1]] < 20)); off`,`	tight = (r < 20 || flags > 0 || final || now < self.nav_caught || (self.nav_i > 0 && level.nav_r[self.nav_path[self.nav_i - 1]] < 20) || (isDefined(edge) && isDefined(level.nav_slim[edge]))); off`);
rep(`if(tight && moving < 70 && self.nav_pressed)`,`if(moving < 70 && self.nav_pressed)`);
rep(`self.nav_caught = now + 400;`,`self.nav_caught = now + 600;`);
fs.writeFileSync(f,s,'latin1');
