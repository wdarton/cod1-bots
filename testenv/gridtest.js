const {build}=require('../tools/nav/grid.js'),{Img}=require('../tools/nav/png.js');const m=process.argv[2],t=Date.now(),g=build(m),N=g.N;
const lost=g.seeds.filter(s=>s.n<0||!N[s.n].main);console.log(m,'nodes',N.length,'main',g.mainCount,'spawns',g.seeds.length,'outside main',lost.length,'crouch',N.filter(n=>n.crouch&&n.main).length,'jump links',N.reduce((s,n)=>s+(n.jump?1:0),0),(Date.now()-t)+'ms');
lost.slice(0,6).forEach(s=>console.log('  lost',s.cls,s.x,s.y,s.z,'node',s.n>=0?JSON.stringify([N[s.n].z,N[s.n].nb]):'none'));
const M=N.filter(n=>n.main),X=M.map(n=>n.x),Y=M.map(n=>n.y),mm=a=>a.reduce((r,v)=>[Math.min(r[0],v),Math.max(r[1],v)],[1e9,-1e9]),[x0,x1]=mm(X),[y0,y1]=mm(Y),[z0,z1]=mm(M.map(n=>n.z)),s=Math.max(1,Math.floor(1300/Math.max(x1-x0,y1-y0)));
const im=new Img((x1-x0+3)*s,(y1-y0+3)*s);console.log('  bounds',x0*16,x1*16,y0*16,y1*16,'z',z0|0,z1|0,'scale',s);
for(const n of [...N].sort((a,b)=>a.z-b.z)){const px=(n.x-x0+1)*s,py=(y1-n.y+1)*s,h=(n.z-z0)/(z1-z0||1);im.rect(px,py,s,s,!n.main?[90,40,40]:n.crouch?[200,120,220]:[40+180*h,110+100*(1-Math.abs(h-.5)*2),200-170*h].map(v=>v*(n.wall?1:0.6)))}
for(const q of g.seeds)if(/teamdeath/.test(q.cls))im.dot((q.x/16-x0+1)*s,(y1-q.y/16+1)*s,3,[255,255,255]);im.save('testenv/'+m+'.png');
