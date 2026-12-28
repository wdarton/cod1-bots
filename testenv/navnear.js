// node testenv/navnear.js <map> x y z r : waypoints near a place, with their links
const fs=require('fs'),[map,x,y,z,r]=process.argv.slice(2),o=[+x,+y,+z],nav=fs.readFileSync(`mod/maps/MP/gametypes/_codbots_nav_${map}.gsc`,'latin1');
const W=[...nav.matchAll(/\bw\(\(([-\d.]+),([-\d.]+),([-\d.]+)\),(\d+)\)/g)].map(m=>m.slice(1).map(Number)),L=[...nav.matchAll(/\be\((\d+),(\d+),(\d+),(\d+)\)/g)].map(m=>m.slice(1).map(Number));
W.forEach((w,i)=>{if(Math.hypot(w[0]-o[0],w[1]-o[1])<+r&&Math.abs(w[2]-o[2])<(+process.argv[7]||90))console.log(i,w.slice(0,3).join(),'r'+w[3],'->',L.filter(l=>l[0]===i).map(l=>`${l[1]}(${W[l[1]].slice(0,3).join()}${l[3]?' f'+l[3]:''} c${l[2]})`).join(' '))});
