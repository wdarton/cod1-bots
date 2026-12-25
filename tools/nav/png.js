const zlib=require('zlib'),fs=require('fs');const crcT=[...Array(256)].map((_,n)=>{for(let k=0;k<8;k++)n=n&1?0xedb88320^(n>>>1):n>>>1;return n>>>0});
class Img{constructor(w,h,bg=[24,26,30]){this.w=w;this.h=h;this.d=Buffer.alloc(w*h*3);for(let i=0;i<w*h;i++)bg.forEach((v,k)=>this.d[i*3+k]=v)}
 set(x,y,c){x|=0;y|=0;if(x<0||y<0||x>=this.w||y>=this.h)return;const o=(y*this.w+x)*3;this.d[o]=c[0];this.d[o+1]=c[1];this.d[o+2]=c[2]}
 rect(x,y,w,h,c){for(let i=0;i<w;i++)for(let j=0;j<h;j++)this.set(x+i,y+j,c)}
 dot(x,y,r,c){for(let i=-r;i<=r;i++)for(let j=-r;j<=r;j++)if(i*i+j*j<=r*r+0.5)this.set(x+i,y+j,c)}
 line(x0,y0,x1,y1,c,t=1){const n=Math.max(Math.abs(x1-x0),Math.abs(y1-y0))|0||1;for(let i=0;i<=n;i++)this.rect(x0+(x1-x0)*i/n-(t>>1),y0+(y1-y0)*i/n-(t>>1),t,t,c)}
 save(f){const raw=Buffer.alloc((this.w*3+1)*this.h);for(let y=0;y<this.h;y++)this.d.copy(raw,y*(this.w*3+1)+1,y*this.w*3,(y+1)*this.w*3);const ch=(t,b)=>{const o=Buffer.alloc(12+b.length);o.writeUInt32BE(b.length,0);o.write(t,4,'latin1');b.copy(o,8);let c=0xffffffff;for(let i=4;i<8+b.length;i++)c=crcT[(c^o[i])&255]^(c>>>8);o.writeUInt32BE((c^0xffffffff)>>>0,8+b.length);return o};const h=Buffer.alloc(13);h.writeUInt32BE(this.w,0);h.writeUInt32BE(this.h,4);h[8]=8;h[9]=2;fs.writeFileSync(f,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ch('IHDR',h),ch('IDAT',zlib.deflateSync(raw)),ch('IEND',Buffer.alloc(0))]))}}
module.exports={Img};
