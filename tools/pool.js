// Runs fn over list, a limited number at a time. What limits it is not the processor but the logs: the game writes a line for
// every command of every bot, and by default (logfile 2) waits for each one to be on disk. With more than about seven servers
// they fell behind real time and bots got stuck. LOGFILE=1 lets the game collect lines first; thirteen servers at once then kept
// time. The end of a console log only appears once the server has closed. JOBS changes the number, LOGFILE=2 the logging.
process.env.LOGFILE??='1';
exports.pool=async(list,fn,most=+process.env.JOBS||12)=>{const out=[];let next=0;await Promise.all(Array.from({length:Math.min(most,list.length)},async(_,k)=>{await new Promise(r=>setTimeout(r,k*900));while(next<list.length){const i=next++;out[i]=await fn(list[i],i)}}));return out};
