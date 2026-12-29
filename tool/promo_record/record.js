/*
 * Records one loop of web/promo/ for the phone apps, with the page's own clock,
 * so no frame is lost on a slow computer. macOS, Google Chrome and Xcode's swift.
 *
 *   node tool/promo_record/record.js      from the root of the repository
 *
 * Writes assets/promo/login_promo.mp4 (1200x780, 24 frames a second) and the
 * still login_promo.jpg. SCENES and HOLD are those of web/promo/promo.js.
 */
const {spawn,execFileSync}=require('child_process'),fs=require('fs'),http=require('http'),os=require('os'),path=require('path');
const SCENES=6,HOLD=7,FPS=24,W=400,H=260,SCALE=3,ROOT=process.cwd(),TMP=fs.mkdtempSync(path.join(os.tmpdir(),'promo-'));
const types={'.html':'text/html','.js':'text/javascript','.ttf':'font/ttf'};
const web=http.createServer((q,r)=>{const u=q.url.split('?')[0],f=u.startsWith('/assets/assets/')?path.join(ROOT,u.slice(7)):path.join(ROOT,'web',u);
 fs.readFile(f,(e,d)=>{r.writeHead(e?404:200,{'Content-Type':types[path.extname(f)]||'application/octet-stream'});r.end(d)})}).listen(0,'127.0.0.1');
const wait=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{
 await wait(100);const debug=9000+Math.floor(Math.random()*900);
 const chrome=spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',['--headless=new','--remote-debugging-port='+debug,'--user-data-dir='+TMP+'/chrome','--no-first-run','about:blank'],{stdio:'ignore'});
 try{
  let tab;for(let i=0;i<80&&!tab;i++){await wait(250);try{tab=(await(await fetch(`http://127.0.0.1:${debug}/json`)).json()).find(t=>t.type==='page')}catch{}}
  const ws=new WebSocket(tab.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let n=0;const open={};
  ws.onmessage=e=>{const m=JSON.parse(e.data);if(m.id)open[m.id](m.result)};
  const send=(method,params={})=>new Promise(r=>{open[++n]=r;ws.send(JSON.stringify({id:n,method,params}))});
  const run=async e=>(await send('Runtime.evaluate',{expression:e,awaitPromise:true})).result?.value;
  await send('Emulation.setDeviceMetricsOverride',{width:W,height:H,deviceScaleFactor:1,mobile:false});
  await send('Page.navigate',{url:`http://127.0.0.1:${web.address().port}/promo/index.html?rec=${SCALE}`});
  for(let i=0;i<120&&!await run('!!window.promoReady');i++)await wait(250);
  const all=SCENES*HOLD*FPS;
  for(let i=0;i<all;i++){
   const d=await run(`promoStep(1/${FPS});document.querySelector('canvas').toDataURL('image/jpeg',.95)`);
   fs.writeFileSync(`${TMP}/${String(i).padStart(5,'0')}.jpg`,Buffer.from(d.split(',')[1],'base64'));
   if(i===5*FPS)fs.writeFileSync('assets/promo/login_promo.jpg',Buffer.from((await run("document.querySelector('canvas').toDataURL('image/jpeg',.82)")).split(',')[1],'base64'));
  }
  await send('Browser.close');
  execFileSync('swift',[path.join(__dirname,'encode.swift'),TMP,TMP+'/promo.mp4',String(FPS)],{stdio:'inherit'});
  fs.copyFileSync(TMP+'/promo.mp4','assets/promo/login_promo.mp4');
 }finally{chrome.kill();web.close();await wait(500);fs.rmSync(TMP,{recursive:true,force:true})}
})().catch(e=>{console.error(e);process.exitCode=1});
