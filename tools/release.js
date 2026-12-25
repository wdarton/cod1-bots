// node tools/release.js : builds release/CodBots-<version>/ and the zip from mod/ and release/src/, and refuses to finish
// if anything private or anything from the game is in it.
const fs=require('fs'),path=require('path'),crypto=require('crypto'),{execFileSync}=require('child_process'),os=require('os');const root=path.resolve(__dirname,'..'),j=(...a)=>path.join(root,...a),rd=f=>fs.readFileSync(j(f),'utf8');
const version=rd('mod/maps/MP/gametypes/_codbots_match.gsc').match(/"codbots_version", "([^"]+)"/)[1],name='CodBots-'+version,out=j('release',name),cb=path.join(out,'codbots');
if(fs.existsSync(out))fs.rmSync(out,{recursive:true});fs.mkdirSync(cb,{recursive:true});
const text=(to,s)=>fs.writeFileSync(path.join(out,to),s.replace(/\r?\n/g,'\r\n'));
fs.cpSync(j('mod/maps'),path.join(cb,'maps'),{recursive:true});fs.copyFileSync(j('mod/game_mp_x86.dll'),path.join(cb,'game_mp_x86.dll'));
const players=fs.existsSync(j('release/src/players.txt'))?rd('release/src/players.txt').trim():'(not measured yet)';
text('README.txt',rd('release/src/README.txt').replace('@PLAYERS@',()=>players));text('COMMANDS.txt',rd('release/src/COMMANDS.txt'));
let cfg=rd('mod/codbots_example.cfg').replace(/^\/\/ CodBots settings\.[^\n]*\n\/\/ Everything here[^\n]*\n/,'// CodBots settings. Change what you like and save. They are read when a match is started.\n// Everything here can also be typed in the console during a match. Bots pick up most changes at once.\n');
if(!cfg.startsWith('// CodBots settings. Change'))throw 'settings header';cfg=cfg.trimEnd()+'\n\n// ---- your own server settings ----\n// To use your own AWE settings as well, remove the two slashes and put in the name of your file from the Main folder.\n// exec awe_mod.cfg\n';
text('codbots/codbots_settings.cfg',cfg);for(const f of ['Play with bots.cmd','Dedicated server.cmd','server_example.cfg'])text('codbots/'+f,rd('release/src/'+f));
fs.mkdirSync(path.join(out,'source'));fs.copyFileSync(j('native/codbots_game.c'),path.join(out,'source','codbots_game.c'));
// ---- checks
const files=[];(function walk(d){for(const e of fs.readdirSync(d,{withFileTypes:true})){const p=path.join(d,e.name);e.isDirectory()?walk(p):files.push(p)}})(out);const rel=p=>path.relative(out,p).replace(/\\/g,'/'),bad=[];
// every value in the user's own settings that could identify or open their server, compared without being shown
const own=j('CoD1/Call of Duty Game of the Year Edition/Main'),secrets=[];for(const f of fs.readdirSync(own).filter(f=>/\.cfg$/i.test(f)))for(const l of fs.readFileSync(path.join(own,f),'latin1').split('\n')){const m=l.match(/^\s*set[as]?\s+(\S+)\s+"?([^"\r\n]*?)"?\s*(\/\/.*)?$/i);if(m&&/pass|host|welcome|name|admin|msg|motd|key/i.test(m[1])&&m[2].trim().length>3)secrets.push([f+' '+m[1],m[2].trim()])}
const me=[os.userInfo().username,os.hostname(),...Object.values(os.networkInterfaces()).flat().filter(a=>!a.internal).map(a=>a.address)].filter(x=>x&&x.length>3);
for(const p of files){const b=fs.readFileSync(p),s=b.toString('latin1'),low=s.toLowerCase();
 for(const [w,v] of secrets)if(s.includes(v))bad.push(`${rel(p)} contains the value of ${w}`);for(const v of me)if(low.includes(v.toLowerCase()))bad.push(rel(p)+' names this PC, its user or its address');
 if(/[A-Z]:\\Users\\|\/c\/Users\/|[\w.]+@(gmail|outlook|hotmail)/i.test(s))bad.push(rel(p)+' contains a personal path or address');if(/^\s*set[as]?\s+(rcon|g_|sv_private)password\s+"?[^"\s]/im.test(s))bad.push(rel(p)+' sets a password');
 if(/localtest|testenv|cod1-bots/.test(s))bad.push(rel(p)+' refers to the test setup');if(/\.(pk3|bsp|exe|efx|dds|wav|mp3)$/i.test(p))bad.push(rel(p)+' looks like a game file')}
for(const p of files.filter(p=>/\.cfg$/.test(p)))fs.readFileSync(p,'latin1').split('\n').forEach((l,i)=>{const c=l.indexOf('//');if(c>=0&&l.slice(c).includes(';'))bad.push(`${rel(p)} line ${i+1}: a semicolon in a comment runs the rest as a command`)});
// nothing may be a copy of a file from the game; the one AWE file with our line added is expected and credited
const sum=b=>crypto.createHash('sha256').update(b).digest('hex'),game=new Set();(function walk(d){for(const e of fs.readdirSync(d,{withFileTypes:true})){const p=path.join(d,e.name);e.isDirectory()?walk(p):game.add(sum(fs.readFileSync(p)))}})(j('reference'));game.add(sum(fs.readFileSync(path.join(own,'game_mp_x86.dll'))));
for(const p of files)if(game.has(sum(fs.readFileSync(p))))bad.push(rel(p)+' is an unchanged game or AWE file');
if(sum(fs.readFileSync(path.join(cb,'game_mp_x86.dll')))!==sum(fs.readFileSync(j('native/accepted/game_mp_x86_dated.dll'))))bad.push('the DLL is not the build Windows accepted');
if(bad.length){console.log('NOT RELEASED:\n  '+[...new Set(bad)].join('\n  '));process.exit(1)}
fs.writeFileSync(path.join(out,'SHA256SUMS.txt'),files.map(p=>`${sum(fs.readFileSync(p))}  ${rel(p)}`).sort((a,b)=>a.slice(66)<b.slice(66)?-1:1).join('\r\n')+'\r\n');
const zip=j('release',name+'.zip');if(fs.existsSync(zip))fs.unlinkSync(zip);{ // written here because Windows' own tool stores the paths with backslashes
 const zlib=require('zlib'),parts=[],dir=[];let at=0;for(const p of [...files,path.join(out,'SHA256SUMS.txt')]){const d=fs.readFileSync(p),c=zlib.deflateRawSync(d,{level:9}),n=Buffer.from(name+'/'+rel(p)),t=fs.statSync(p).mtime,h=Buffer.alloc(30);h.writeUInt32LE(0x04034b50,0);h.writeUInt16LE(20,4);h.writeUInt16LE(8,8);h.writeUInt16LE(t.getHours()<<11|t.getMinutes()<<5|t.getSeconds()>>1,10);h.writeUInt16LE((t.getFullYear()-1980)<<9|(t.getMonth()+1)<<5|t.getDate(),12);h.writeUInt32LE(zlib.crc32(d),14);h.writeUInt32LE(c.length,18);h.writeUInt32LE(d.length,22);h.writeUInt16LE(n.length,26);
  const k=Buffer.alloc(46);k.writeUInt32LE(0x02014b50,0);k.writeUInt16LE(20,4);h.copy(k,6,4,30);k.writeUInt32LE(at,42);dir.push(k,n);parts.push(h,n,c);at+=30+n.length+c.length}
 const cd=Buffer.concat(dir),e=Buffer.alloc(22);e.writeUInt32LE(0x06054b50,0);e.writeUInt16LE(dir.length/2,8);e.writeUInt16LE(dir.length/2,10);e.writeUInt32LE(cd.length,12);e.writeUInt32LE(at,16);fs.writeFileSync(zip,Buffer.concat([...parts,cd,e]))}
console.log(`${name}: ${files.length} files, ${(files.reduce((a,p)=>a+fs.statSync(p).size,0)/1024).toFixed(0)} KB, zip ${(fs.statSync(zip).size/1024).toFixed(0)} KB\nchecked against ${secrets.length} private values from the server's own settings, ${me.length} names and addresses of this PC, and ${game.size} game files: nothing found`);for(const p of files.map(rel).sort())console.log('  '+p);
