// node tools/checkcomments.js : is there code hidden behind a comment? "// words if(...) ...; more++;" on one line still compiles, and the rest of the line silently never runs.
// That has happened three times (once it kept the bots from ever planting a bomb), so testenv/final.sh asks here first. Looks through mod/ and tests/, not at the data files.
const fs=require('fs'),path=require('path'),root=path.join(__dirname,'..');let bad=0,files=0;
function walk(d){for(const e of fs.readdirSync(d,{withFileTypes:true})){const p=path.join(d,e.name);if(e.isDirectory())walk(p);else if(/\.gsc$/i.test(e.name)&&!/_mp_\w+\.gsc$/i.test(e.name))check(p)}}
function check(p){files++;fs.readFileSync(p,'utf8').split(/\r?\n/).forEach((l,i)=>{const t=l.replace(/"(?:[^"\\]|\\.)*"/g,m=>'"'+'.'.repeat(m.length-2)+'"'),c=t.indexOf('//');if(c<0||!t.slice(0,c).trim())return;const r=t.slice(c+2);
 if(/;\s*\}|\w\s*(\+\+|--)\s*;|\bif\s*\(.*\).*;|\b\w[\w.\[\]]*\s=\s[^;]+;|\b\w+\([^)]*\)\s*;/.test(r)){bad++;console.log(path.relative(root,p)+':'+(i+1)+': '+l.slice(c).slice(0,200))}})}
walk(path.join(root,'mod'));walk(path.join(root,'tests'));console.log(files+' files, '+bad+' lines with code behind a comment');process.exit(bad?1:0);
