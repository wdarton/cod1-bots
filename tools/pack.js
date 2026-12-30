// Puts the scripts of the mod into one .pk3 (a plain zip), the way they are released and tested.
// Why not leave them as loose files: with sv_pure 1, the default, a game hosted from the game window may only read .pk3 files as soon as the
// host has joined. Every round of Search and Destroy, and every map_restart, reads the scripts again. Loose ones are then no longer found, the
// match goes on with AWE's own files, and the bots stand still for good.
const fs=require('fs'),path=require('path'),zlib=require('zlib');
const NAME='zz_codbots_svr_.pk3'; // _svr_ in the name: the game never downloads it to the people who join (patch notes of 1.5), and they do not need it. zz: read after AWE's and the game's own files, so that it wins
function files(d,at=''){return fs.readdirSync(d,{withFileTypes:true}).sort((a,b)=>a.name<b.name?-1:1).flatMap(e=>e.isDirectory()?files(path.join(d,e.name),at+e.name+'/'):[at+e.name])}
// dir: a folder that holds maps/. The folder is replaced by the archive. Same content, same bytes: no dates in it.
function pack(dir){
  const src=path.join(dir,'maps');if(!fs.existsSync(src))return null;const body=[],head=[];let at=0;
  for(const f of files(src)){const name=Buffer.from('maps/'+f,'latin1'),raw=fs.readFileSync(path.join(src,f)),z=zlib.deflateRawSync(raw,{level:9}),crc=zlib.crc32(raw)>>>0;
    const common=Buffer.alloc(26);common.writeUInt16LE(20,0);common.writeUInt16LE(0,2);common.writeUInt16LE(8,4);common.writeUInt16LE(0,6);common.writeUInt16LE(0x21,8);common.writeUInt32LE(crc,10);common.writeUInt32LE(z.length,14);common.writeUInt32LE(raw.length,18);common.writeUInt16LE(name.length,22);common.writeUInt16LE(0,24);
    const l=Buffer.concat([Buffer.from([0x50,0x4b,3,4]),common,name,z]),tail=Buffer.alloc(14);tail.writeUInt32LE(at,10);body.push(l);head.push(Buffer.concat([Buffer.from([0x50,0x4b,1,2,20,0]),common,tail,name]));at+=l.length}
  const c=Buffer.concat(head),end=Buffer.alloc(22);end.writeUInt32LE(0x06054b50,0);end.writeUInt16LE(head.length,8);end.writeUInt16LE(head.length,10);end.writeUInt32LE(c.length,12);end.writeUInt32LE(at,16);
  fs.writeFileSync(path.join(dir,NAME),Buffer.concat([...body,c,end]));fs.rmSync(src,{recursive:true,force:true});return{name:NAME,files:head.length,bytes:at+c.length+22}}
module.exports={pack,NAME};
if(require.main===module)console.log(pack(process.argv[2]));
