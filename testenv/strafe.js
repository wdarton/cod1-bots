// looks for the code that reads the sideways number of a player command, to see from which value on the game counts it as strafing
const fs=require('fs');const b=fs.readFileSync('CoD1/Call of Duty Game of the Year Edition/Main/game_mp_x86.dll');const T=0x1000,E=0x55000,va=i=>(0x20000000+i).toString(16);
const hits=[];for(let i=T;i<T+E;i++){const m=b[i+2]??0;const modrm8=(m&0xc0)===0x40&&(m&7)!==4;if(b[i]===0x0f&&b[i+1]===0xbe&&modrm8&&b[i+3]===0x19)hits.push([i,'movsx']);if((b[i]===0x8a||b[i]===0x80||b[i]===0x38||b[i]===0x3a)&&(b[i+1]&0xc0)===0x40&&(b[i+1]&7)!==4&&b[i+2]===0x19)hits.push([i,'byte op '+b[i].toString(16)])}
for(const[i,w]of hits)console.log(va(i),w,b.subarray(i-14,i+46).toString('hex').replace(/(..)/g,'$1 '));
