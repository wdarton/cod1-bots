const fs=require('fs');const one=(f,L)=>{let s=fs.readFileSync(f,'utf8');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' '+(s.split(a).length-1)+' '+a.slice(0,70));s=s.replace(a,()=>b)}fs.writeFileSync(f,s)};
one('tools/closetest.js',[["if(process.argv[2]==='hang'){console.log(srv(HOST,{HOSTED:'1',...(process.argv[3]?{PLAYER:'1'}:{})}));","if(process.argv[2]==='hang'){console.log(srv(HOST,process.argv[3]==='server'?{}:{HOSTED:'1',...(process.argv[3]?{PLAYER:'1'}:{})}));"],
[" h=spawn(process.execPath,[__filename,'hang','player']"," h=spawn(process.execPath,[__filename,'hang','server'],{stdio:'ignore'});await until(()=>ours().length,20);await sleep(3000);h.kill();T('interrupted_test_without_a_window',await until(()=>!ours().length,30),'the guard stopped its server');\n h=spawn(process.execPath,[__filename,'hang','player']"]]);
one('tools/m5test.js',[["    await run(['stop'],env);await sleep(1500);await run(args,env);await run(['wait','InitGame','25'],env);const e=","    const rate=async v=>{await run(['rcon','codbots_updates',v],env);await sleep(2000);return cv('sv_fps')},r0=await cv('sv_fps'),r1=await rate('20'),r2=await rate('30'),pr=await cv('codbots_problems'),r3=await rate('0'),r4=await rate('40');T('updates_a_second',[r0,r1,r2,r3,r4].join()==='40,20,20,20,40'&&/codbots_updates '30'/.test(pr),`${r0} by default, 20 -> ${r1}, 30 is refused (${r2}), 0 leaves the server's own (${r3}), back to ${r4}`);\n    await run(['stop'],env);await sleep(1500);await run(args,env);await run(['wait','InitGame','25'],env);const e="]]);
one('release/src/COMMANDS.txt',[["HOW GOOD THEY ARE\n",`HOW SMOOTH
  codbots_updates 40         how often a second the server moves everyone and
                             tells the players. 40 looks smoother, 20 is the
                             game's own, 0 leaves your server's sv_fps alone

HOW GOOD THEY ARE
`]]);
