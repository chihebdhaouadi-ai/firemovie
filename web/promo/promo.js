/*
 * The 3D scene on the sign-in page: a bee flies between seven stages and lights
 * each one with its lamp, seen through a 35mm film look.
 *
 * The app (login_promo.dart) talks to it with postMessage:
 *   in   {promo:'go',scene:2}  {promo:'play',on:false}  {promo:'eyes',shut:[1,0]}
 *   out  {promo:'ready'}  {promo:'scene',scene:2}  {promo:'failed'}
 * Keep the order and HOLD in step with PromoScene in promo_stage.dart. The phone
 * apps play assets/promo/login_promo.mp4, a recording of this page.
 */
{
const TAU=Math.PI*2,still=matchMedia('(prefers-reduced-motion: reduce)').matches,CAP=+new URLSearchParams(location.search).get('cap')||0;
const tell=(promo,more)=>parent!==self&&parent.postMessage({promo,...more},location.origin);
/* The word of the logo (assets/lottie/bfilm_logo_*.json). */
const WORDMARK='M508.7 292C508.7 292 513.2 281.8 513.2 281.8C528.3 282.2 540.8 284.5 550.7 288.9C560.6 293.2 567.9 299.1 572.8 306.6C577.6 314.1 580 322.9 580 332.9C580 343.4 577.6 352.9 572.7 361.2C567.9 369.5 560.6 376.1 550.9 380.8C541.2 385.6 529.1 388 514.6 388C514.6 388 370 388 370 388C370 388 385.1 287.4 385.1 287.4C385.1 287.4 370 192 370 192C370 192 509.4 192 509.4 192C527.6 192 541.7 196.2 551.8 204.7C561.9 213.1 566.9 224.8 566.9 239.7C566.9 248 565 255.8 561.2 263.3C557.4 270.8 551.3 277.1 542.8 282.2C534.3 287.3 523 290.6 508.7 292ZM423.4 375.4C423.4 375.4 402.7 350.1 402.7 350.1C402.7 350.1 500.2 350.1 500.2 350.1C508 350.1 514.1 348.2 518.4 344.4C522.8 340.6 525 335.2 525 328.4C525 321.7 522.6 316.3 517.9 312.1C513.1 308 506.1 305.9 496.9 305.9C496.9 305.9 416.5 305.9 416.5 305.9C416.5 305.9 416.5 268.9 416.5 268.9C416.5 268.9 489.5 268.9 489.5 268.9C495.9 268.9 501.3 267 505.6 263.3C509.8 259.6 512 254.5 512 248C512 242.8 510.1 238.4 506.4 235C502.7 231.6 497.4 229.9 490.6 229.9C490.6 229.9 402.9 229.9 402.9 229.9C402.9 229.9 423.4 204.7 423.4 204.7C423.4 204.7 436.9 287.4 436.9 287.4C436.9 287.4 423.4 375.4 423.4 375.4ZM633.1 272.2C633.1 272.2 775.3 272.2 775.3 272.2C775.3 272.2 775.3 318.1 775.3 318.1C775.3 318.1 633.1 318.1 633.1 318.1C633.1 318.1 633.1 272.2 633.1 272.2ZM780.1 192C780.1 192 780.1 237.8 780.1 237.8C780.1 237.8 634.8 237.8 634.8 237.8C634.8 237.8 660.9 212 660.9 212C660.9 212 660.9 388 660.9 388C660.9 388 606.6 388 606.6 388C606.6 388 606.6 192 606.6 192C606.6 192 780.1 192 780.1 192ZM804.6 236.4C804.6 236.4 831.4 241.7 831.4 241.7C831.4 241.7 858.1 236.4 858.1 236.4C858.1 236.4 858.1 388 858.1 388C858.1 388 804.6 388 804.6 388C804.6 388 804.6 236.4 804.6 236.4ZM831.3 224.2C822.1 224.2 814.6 221.9 808.8 217.2C803.1 212.6 800.2 206.3 800.2 198.3C800.2 190.4 803.1 184.1 808.8 179.4C814.6 174.7 822.1 172.4 831.3 172.4C840.8 172.4 848.4 174.7 854 179.4C859.7 184.1 862.5 190.4 862.5 198.3C862.5 206.3 859.7 212.6 854 217.2C848.4 221.9 840.8 224.2 831.3 224.2ZM887.5 186.8C887.5 186.8 940.9 186.8 940.9 186.8C940.9 186.8 940.9 388 940.9 388C940.9 388 887.5 388 887.5 388C887.5 388 887.5 186.8 887.5 186.8ZM963.3 238.7C963.3 238.7 1016.7 238.7 1016.7 238.7C1016.7 238.7 1026.5 298.4 1026.5 298.4C1026.5 298.4 1026.5 388 1026.5 388C1026.5 388 973.1 388 973.1 388C973.1 388 973.1 290.3 973.1 290.3C973.1 290.3 963.3 238.7 963.3 238.7ZM1078 234.4C1091.7 234.4 1103.4 237.3 1113 243C1122.6 248.7 1129.9 256.8 1135 267.3C1140 277.8 1142.5 290.2 1142.5 304.5C1142.5 304.5 1142.5 388 1142.5 388C1142.5 388 1089.1 388 1089.1 388C1089.1 388 1089.1 312.3 1089.1 312.3C1089.1 301.1 1086.6 292.5 1081.5 286.6C1076.5 280.8 1069.1 277.8 1059.5 277.8C1052.7 277.8 1046.8 279.4 1041.9 282.5C1036.9 285.6 1033.1 290 1030.5 295.8C1027.8 301.5 1026.5 308.3 1026.5 316.2C1026.5 316.2 1010 307.6 1010 307.6C1012 291.7 1016.3 278.2 1022.7 267.4C1029.2 256.5 1037.2 248.3 1046.7 242.8C1056.2 237.2 1066.7 234.4 1078 234.4ZM1193.8 234.4C1207.5 234.4 1219.2 237.3 1228.9 243C1238.6 248.7 1246 256.8 1251 267.3C1256.1 277.8 1258.6 290.2 1258.6 304.5C1258.6 304.5 1258.6 388 1258.6 388C1258.6 388 1205.2 388 1205.2 388C1205.2 388 1205.2 312.3 1205.2 312.3C1205.2 301.1 1202.6 292.5 1197.6 286.6C1192.5 280.8 1185.1 277.8 1175.5 277.8C1168.7 277.8 1162.9 279.4 1157.9 282.5C1152.9 285.6 1149.1 290 1146.5 295.8C1143.9 301.5 1142.5 308.3 1142.5 316.2C1142.5 316.2 1126 307.6 1126 307.6C1128.1 291.7 1132.3 278.2 1138.7 267.4C1145.1 256.5 1153 248.3 1162.6 242.8C1172.1 237.2 1182.5 234.4 1193.8 234.4Z';

/* c: colour of the light. bee: where it hovers. to: what the lamp points at. k: how strong the beam is. */
const story=[
 {c:'#ffbe55',bee:[0,2.75],to:[0,-1.6,.2]},   // Top 5
 {c:'#58e0b4',bee:[0,2.6],to:[0,-2.4,.3]},   // Watchlist to Watched
 {c:'#5fd0ff',bee:[-1.4,2.6],to:[.2,-2.3,.2],k:.6},   // A watch challenge
 {c:'#ff86ac',bee:[1.35,2.2],to:[.1,-1.9,.2],k:.42},   // A take
 {c:'#ff9a5c',bee:[1.3,2.65],to:[0,-2.4,.2],k:.42},   // A debate
 {c:'#ff9ec0',bee:[.9,2.75],to:[0,-2.2,.2],k:.35},   // A chat
 {c:'#ad93ff',bee:[0,2.3],to:[0,-2.6,.4]}   // The name
];
const S=story.length,HOLD=6.2;
let target=0,playing=!still,since=0,dirty=true,eyesShut=[0,0];
const idx=()=>((target%S)+S)%S;
function go(n){if(!n)return;target+=n;since=0;dirty=true;tell('scene',{scene:idx()})}
addEventListener('message',({data:d,origin})=>{if(origin!==location.origin||!d?.promo)return;
 if(d.promo==='go')go(d.scene-idx());else if(d.promo==='play')playing=!still&&d.on;else if(d.promo==='eyes')eyesShut=d.shut;dirty=true});

function start(){
const T=THREE,box=document.body;
const ren=new T.WebGLRenderer({antialias:true,powerPreference:'high-performance'});
ren.setPixelRatio(Math.min(devicePixelRatio,2));ren.toneMapping=T.ACESFilmicToneMapping;ren.toneMappingExposure=1.05;
box.prepend(ren.domElement);
const scene=new T.Scene();scene.background=new T.Color(0);
const cam=new T.PerspectiveCamera(30,1,.1,80);

/* Soft studio panels, only for reflections on the bee. */
{const s=new T.Scene();const panel=(x,y,z,w,h,k)=>{const m=new T.Mesh(new T.PlaneGeometry(w,h),new T.MeshBasicMaterial({color:new T.Color(k,k,k),side:T.DoubleSide}));m.position.set(x,y,z);m.lookAt(0,0,0);s.add(m)};
 panel(-5,5,4,4,4,7);panel(6,2,2,1.4,7,5);panel(0,7,-3,8,2,5);panel(-6,-1,-3,1,6,3);
 const p=new T.PMREMGenerator(ren);scene.environment=p.fromScene(s,.03).texture;}

/* ---------- Bee: the logo's head, now with a body ---------- */
const bee=new T.Group(),head=new T.Group();scene.add(bee);bee.add(head);
const ivory=new T.MeshPhysicalMaterial({color:0xf3eee2,roughness:.34,clearcoat:.7,clearcoatRoughness:.18,envMapIntensity:.55});
const black=new T.MeshPhysicalMaterial({color:0x0b0a09,roughness:.22,clearcoat:1,envMapIntensity:.9});
const ball=new T.SphereGeometry(1,64,48);
const blob=(m,p,s,to)=>{const o=new T.Mesh(ball,m);o.position.set(...p);o.scale.set(...s);to.add(o);return o};
const tube=(m,pts,r,to)=>{const c=new T.CatmullRomCurve3(pts.map(p=>new T.Vector3(...p)));to.add(new T.Mesh(new T.TubeGeometry(c,24,r,14),m));for(const p of [pts[0],pts.at(-1)])blob(m,p,[r,r,r],to)};
blob(ivory,[0,0,0],[1.18,.98,.98],head);
for(const s of[-1,1])tube(ivory,[[.42*s,.78,0],[.47*s,1.15,.02],[.65*s,1.5,.06],[.92*s,1.82,.12]],.09,head);
const eyes=[-1,1].map(()=>{const e=new T.Group();blob(black,[0,0,0],[.18,.34,.07],e);blob(new T.MeshBasicMaterial({color:0xffffff}),[-.05,.14,.065],[.04,.06,.015],e);head.add(e);return e});
const lids=[-1,1].map(()=>{const l=new T.Mesh(new T.TorusGeometry(.2,.042,12,32,Math.PI*.8),black);head.add(l);return l});
/* Body turned on a lathe, striped by a small texture. */
const prof=[[.02,-2.62],[.1,-2.54],[.27,-2.3],[.5,-1.98],[.69,-1.6],[.74,-1.25],[.64,-.92],[.42,-.68],[.02,-.6]];
const line=new T.SplineCurve(prof.map(p=>new T.Vector2(...p))).getPoints(60);
const sc=document.createElement('canvas');sc.width=4;sc.height=256;{const g=sc.getContext('2d');g.fillStyle='#f0a81c';g.fillRect(0,0,4,256);g.fillStyle='#0d0b09';[[80,30],[137,29],[190,24],[236,20]].forEach(([y,h])=>g.fillRect(0,y,4,h))}
const st=new T.CanvasTexture(sc);st.colorSpace=T.SRGBColorSpace;st.anisotropy=8;
bee.add(new T.Mesh(new T.LatheGeometry(line,64),new T.MeshPhysicalMaterial({map:st,roughness:.36,clearcoat:.6,clearcoatRoughness:.2,envMapIntensity:.6})));
for(let i=0;i<22;i++){const a=i/22*TAU;blob(ivory,[Math.cos(a)*.47,-.86+Math.sin(i*2.4)*.04,Math.sin(a)*.47],[.15,.17,.15],bee)}
for(const s of[-1,1]){tube(black,[[.5*s,-1.12,.4],[.72*s,-1.22,.66],[.6*s,-1.42,.86]],.055,bee);tube(black,[[.5*s,-1.62,.38],[.74*s,-1.78,.56],[.66*s,-2,.7]],.05,bee)}
const lampMat=new T.MeshBasicMaterial({color:0xffffff,toneMapped:false});
const lamp=blob(lampMat,[0,-2.6,0],[.15,.17,.15],bee);
/* Wings */
const wc=document.createElement('canvas');wc.width=wc.height=256;{const g=wc.getContext('2d');const s=g.createLinearGradient(0,0,256,0);s.addColorStop(0,'#ffffffb0');s.addColorStop(1,'#ffffff50');g.fillStyle=s;g.fillRect(0,0,256,256);g.strokeStyle='#fff';g.lineWidth=3;for(let i=0;i<6;i++){g.beginPath();g.moveTo(0,128);g.quadraticCurveTo(120,128+(i-2.5)*50,256,128+(i-2.5)*86);g.stroke()}}
const wt=new T.CanvasTexture(wc);
function wing(L,W){const s=new T.Shape();s.moveTo(0,0);s.bezierCurveTo(L*.25,W*.9,L*.9,W*1.1,L,W*.25);s.bezierCurveTo(L*1.05,-W*.45,L*.4,-W*.55,0,0);
 const g=new T.ShapeGeometry(s,40),p=g.attributes.position,u=g.attributes.uv;for(let i=0;i<p.count;i++)u.setXY(i,p.getX(i)/L,.5+p.getY(i)/W/2.4);
 return new T.Mesh(g,new T.MeshPhysicalMaterial({map:wt,color:0xdfeeff,transparent:true,opacity:.8,side:T.DoubleSide,roughness:.15,iridescence:1,iridescenceIOR:1.5,envMapIntensity:1.3,depthWrite:false}))}
const wings=[];for(const s of[-1,1])for(const[L,W,y,r]of[[2.35,.95,-.95,.42],[1.6,.66,-1.25,-.18]]){const h=new T.Group(),w=wing(L,W);w.rotation.z=r;h.position.set(.25*s,y,-.42);h.scale.x=s;h.add(w);bee.add(h);wings.push({h,s,k:r>0?1:.75})}

/* ---------- Light ---------- */
const glowTex=(()=>{const c=document.createElement('canvas');c.width=c.height=256;const g=c.getContext('2d'),r=g.createRadialGradient(128,128,0,128,128,128);
 for(let i=0;i<=16;i++){const q=i/16,a=(1-q)**2.6;r.addColorStop(q,`rgba(255,255,255,${a})`)}g.fillStyle=r;g.fillRect(0,0,256,256);return new T.CanvasTexture(c)})();
const glow=(s,o,z)=>{const m=new T.Sprite(new T.SpriteMaterial({map:glowTex,blending:T.AdditiveBlending,transparent:true,opacity:o,depthWrite:false,toneMapped:false}));m.scale.set(s,s,1);m.position.z=z;scene.add(m);return m};
const halo=glow(10,.34,-2.4),flare=glow(1.7,.95,.4),pool=glow(1,.7,.2);pool.scale.set(7,1.3,1);
/* Projector rays turning slowly behind the bee */
const rayU={c:{value:new T.Color()},t:{value:0}};
const rays=new T.Mesh(new T.PlaneGeometry(15,15),new T.ShaderMaterial({uniforms:rayU,transparent:true,depthWrite:false,blending:T.AdditiveBlending,
 vertexShader:'varying vec2 p;void main(){p=uv*2.-1.;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
 fragmentShader:'uniform vec3 c;uniform float t;varying vec2 p;void main(){float r=length(p),a=atan(p.y,p.x);float k=.5+.5*sin(a*9.+t*.16);k*=.55+.45*sin(a*14.-t*.11);k=k*k+.25*(.5+.5*sin(a*23.+t*.2));float f=pow(max(0.,1.-r),2.2)*smoothstep(.02,.2,r);gl_FragColor=vec4(c*k*f*.62,1.);}'}));
rays.position.z=-2.7;scene.add(rays);
scene.add(new T.HemisphereLight(0xffffff,0x1a1614,.5));
const key=new T.DirectionalLight(0xfff4e2,1.9);key.position.set(-4,6,7);scene.add(key);
const rims=[-1,1].map(s=>{const l=new T.PointLight(0xffffff,60,0,2);l.position.set(3.4*s,2.4,-2.6);scene.add(l);return l});
const under=new T.PointLight(0xffffff,9,0,2);scene.add(under);
/* The beam is a cone that fades at its edges and towards the floor. */
const FLOOR=-3.5,PH=2.05,PW=PH*2/3;
const beamU={c:{value:new T.Color()},t:{value:0}};
const beamG=new T.CylinderGeometry(.09,1.75,1,72,1,true);beamG.translate(0,-.5,0);
const beam=new T.Mesh(beamG,new T.ShaderMaterial({uniforms:beamU,transparent:true,depthWrite:false,side:T.DoubleSide,blending:T.AdditiveBlending,
 vertexShader:'varying vec2 u;varying vec3 n,v;void main(){u=uv;n=normalize(normalMatrix*normal);vec4 p=modelViewMatrix*vec4(position,1.);v=normalize(-p.xyz);gl_Position=projectionMatrix*p;}',
 fragmentShader:'uniform vec3 c;uniform float t;varying vec2 u;varying vec3 n,v;void main(){float e=pow(abs(dot(normalize(n),normalize(v))),2.2);float f=mix(.34,1.25,pow(u.y,1.6))*smoothstep(0.,.18,u.y);float s=.88+.12*sin(u.x*44.+t*.5)*sin(u.x*17.-t*.3);gl_FragColor=vec4(c*e*f*s,1.);}'}));
scene.add(beam);
/* Dust in the light */
const D=innerWidth<700?150:260,dp=new Float32Array(D*3),ds=[];for(let i=0;i<D;i++)ds.push([Math.random(),Math.random()*TAU,Math.sqrt(Math.random()),.3+Math.random()*.7]);
const dg=new T.BufferGeometry();dg.setAttribute('position',new T.BufferAttribute(dp,3));
const dust=new T.Points(dg,new T.PointsMaterial({map:glowTex,size:.075,transparent:true,opacity:.75,depthWrite:false,blending:T.AdditiveBlending}));dust.frustumCulled=false;scene.add(dust);

/* ---------- Building blocks for the stages ---------- */
const redraw=[];                                    // canvases drawn again once the font is in
function art(w,h,draw){const c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d'),x=new T.CanvasTexture(c);x.colorSpace=T.SRGBColorSpace;x.anisotropy=8;
 const d=()=>{g.clearRect(0,0,w,h);g.save();draw(g,w,h);g.restore();x.needsUpdate=true};d();redraw.push(d);return x}
const rr=(w,h,r)=>{const s=new T.Shape(),x=-w/2,y=-h/2;s.moveTo(x+r,y);s.lineTo(x+w-r,y);s.quadraticCurveTo(x+w,y,x+w,y+r);s.lineTo(x+w,y+h-r);s.quadraticCurveTo(x+w,y+h,x+w-r,y+h);s.lineTo(x+r,y+h);s.quadraticCurveTo(x,y+h,x,y+h-r);s.lineTo(x,y+r);s.quadraticCurveTo(x,y,x+r,y);return s};
const flat=(map,o)=>new T.MeshBasicMaterial({map,toneMapped:false,...o});
const gloss=(color,o)=>new T.MeshPhysicalMaterial({color,roughness:.34,clearcoat:.7,clearcoatRoughness:.2,envMapIntensity:.6,...o});
const solid=(shape,d,m,b=.03)=>new T.Mesh(new T.ExtrudeGeometry(shape,{depth:d,bevelEnabled:true,bevelSize:b,bevelThickness:b,bevelSegments:4,curveSegments:20}),m);
/* A slab with a printed face; its middle is 0,0 and the face looks at +z. */
function slab(w,h,r,d,m,map){const g=new T.Group(),b=solid(rr(w-.06,h-.06,r),d,m);b.position.z=-d-.03;g.add(b);
 if(map){const fg=new T.ShapeGeometry(rr(w-.06,h-.06,r),16),p=fg.attributes.position,u=fg.attributes.uv;for(let i=0;i<p.count;i++)u.setXY(i,p.getX(i)/w+.5,p.getY(i)/h+.5);const f=new T.Mesh(fg,flat(map));f.position.z=.006;g.add(f)}return g}
const prints={};for(const k in pics)prints[k]=art(380,562,g=>g.drawImage(pics[k],0,0,380,562));
const film=(k,w)=>slab(w,w*1.48,.05,.07,gloss(0x3a3733),prints[k]);
const at=(o,x,y,z=0)=>{o.position.set(x,y,z);return o};
const txt=(g,s,x,y,size,color,weight=600,align='left')=>{g.font=`${weight} ${size}px "IBM Plex Sans", sans-serif`;g.fillStyle=color;g.textAlign=align;g.textBaseline='middle';g.fillText(s,x,y)};
const small=new T.SphereGeometry(1,28,20);
/* A small bee, for the people in the scenes. */
function mini(color){const g=new T.Group(),m=gloss(color);const b=(mm,p,s)=>{const o=new T.Mesh(small,mm);o.position.set(...p);o.scale.set(...s);g.add(o)};b(m,[0,0,0],[1.18,.98,.95]);
 for(const s of[-1,1]){const c=new T.CatmullRomCurve3([[.42*s,.75,0],[.5*s,1.2,.02],[.9*s,1.8,.1]].map(p=>new T.Vector3(...p)));g.add(new T.Mesh(new T.TubeGeometry(c,12,.1,8),m));b(m,[.9*s,1.8,.1],[.1,.1,.1]);b(black,[.44*s,0,.86],[.17,.33,.1])}return g}
const pop=(t,d=0,len=.65)=>{const x=T.MathUtils.clamp((t-d)/len,0,1)-1;return Math.max(.001,1+2.2*x*x*x+1.2*x*x)};
const glide=(t,d=0,len=.8)=>1-(1-T.MathUtils.clamp((t-d)/len,0,1))**3;
const paper=()=>gloss(0xf3eee2),INK='#14110f',GREY='#6a675f';
const sets=[];const stageFor=build=>{const g=new T.Group();const up=build(g);const m=g.clone(true),a=[],b=[];g.traverse(o=>a.push(o));m.traverse(o=>b.push(o));const wrap=new T.Group();wrap.scale.y=-1;wrap.position.y=FLOOR*2;wrap.add(m);scene.add(g,wrap);sets.push({g,wrap,up,pairs:a.map((o,i)=>[o,b[i]]),t:0})};

/* A printed card: 300 canvas pixels to one unit. */
const card=(w,h,r,bg,draw,d=.14)=>slab(w,h,r,d,gloss(new T.Color(bg)),art(Math.round(w*300),Math.round(h*300),(c,W,H)=>{c.fillStyle=bg;c.fillRect(0,0,W,H);draw(c,W,H)}));
const IV='#f6f2e8',DK='#2b2a28';
const cover=(c,k,x,y,w,h)=>{const i=pics[k],r=Math.max(w/i.width,h/i.height),sw=w/r,sh=h/r;c.drawImage(i,(i.width-sw)/2,(i.height-sh)/2,sw,sh,x,y,w,h)};
const spin=(t,d,n=1)=>(1-glide(t,d,1))*TAU*n;
const tick=()=>{const ck=new T.Shape();ck.moveTo(-.55,.05);ck.lineTo(-.3,.3);ck.lineTo(-.1,.08);ck.lineTo(.42,.62);ck.lineTo(.66,.38);ck.lineTo(-.1,-.42);ck.closePath();
 const m=new T.Group(),d=new T.Mesh(new T.CylinderGeometry(.27,.27,.09,36),gloss(0x1fb885));d.rotation.x=Math.PI/2;const c=solid(ck,.08,gloss(0xffffff),.02);c.scale.setScalar(.25);c.position.set(0,-.02,.05);m.add(d,c);return m};

/* 1. Top 5: a podium that fills up from fifth to first */
stageFor(g=>{
 const place=[[5,2.16,.42,'parasite'],[3,1.08,.82,'interstellar'],[1,0,1.25,'godfather'],[2,-1.08,1.02,'spirited'],[4,-2.16,.6,'pulp']].map(([n,x,h,f])=>{
  const top=n===1,w=top?1.08:.95,b=card(1.04,h,.06,top?'#f3b02c':'#f1ecdf',(c,W,H)=>txt(c,String(n),W/2,H/2+4,Math.min(170,H*.78),INK,700,'center'),.75);
  at(b,x,FLOOR+h/2,.25);g.add(b);const p=film(f,w);g.add(p);return{n,x,h,b,p,w}});
 return(t,a)=>place.forEach(({n,x,h,b,p,w})=>{const k=glide(t,.1+(5-n)*.08);b.scale.y=Math.max(.001,k);b.position.y=FLOOR+h*k/2;
  const f=T.MathUtils.clamp((t-.5-(5-n)*.3)/.55,0,1),q=f<.72?(f/.72)**2:1-Math.sin((f-.72)/.28*Math.PI)*.05;p.visible=f>0;p.position.set(x,FLOOR+h+w*.75+.02+(1-q)*3.4,-.05);p.rotation.y=(1-q)*1.4+Math.sin(a*.9+n)*.07})});

/* 2. Collections: a film leaves the watchlist, turns over and lands in Watched */
stageFor(g=>{
 const fan=(x,keys)=>keys.map((k,i)=>{const p=film(k,1.12),o=i-(keys.length-1)/2;g.add(p);return{p,x:x+o*.42,y:-1.72-Math.abs(o)*.07,z:-.35+i*.11,r:-o*.13,i}});
 const left=fan(-1.47,['br2049','pastlives','budapest','oppenheimer']),right=fan(1.47,['matrix','fightclub','whiplash','getout']);
 const label=(x,name,n,c)=>[n[0],n[1]].map(v=>{const l=card(2.45,.52,.24,c,(q,W,H)=>{txt(q,name,44,H/2+4,68,INK,700);txt(q,v,W-44,H/2+4,68,INK,700,'right')});at(l,x,-3.2,.5);g.add(l);return l});
 const a1=label(-1.47,'Watchlist',['5','4'],'#f1ecdf'),b1=label(1.47,'Watched',['48','49'],'#8fe3c4');
 const mv=film('dune2',1.24),ok=tick();g.add(mv,ok);
 return(t,a)=>{[...left,...right].forEach(({p,x,y,z,r,i})=>{const k=glide(t,.1+i*.1,.8);p.scale.setScalar(k||.001);p.position.set(x,y+Math.sin(a*1.2+i)*.02,z);p.rotation.z=r*k});
  const q=T.MathUtils.clamp((t-1.8)/1.25,0,1),e=q*q*(3-2*q),done=t>2.95;
  mv.scale.setScalar(pop(t,.6)*(1+Math.sin(e*Math.PI)*.18));mv.position.set(-1.47+2.94*e,-1.66+Math.sin(e*Math.PI)*.95,.32+Math.sin(e*Math.PI)*.7);mv.rotation.set(0,e*TAU,-Math.sin(e*Math.PI)*.2);
  ok.scale.setScalar(1.5*pop(t,3.05,.5));ok.position.set(2,-2.4,.62);ok.rotation.y=spin(t,3.05);
  const s=pop(t,.25);[[a1,0],[b1,0]].forEach(([l])=>l.forEach((m,i)=>{m.visible=(i===1)===done;m.scale.setScalar(s*(done?1+.12*Math.max(0,1-(t-2.95)*2.5):1))}))}});

/* 3. A watch challenge: everyone races along a strip of film */
stageFor(g=>{
 const pick=['memento','begins','prestige','inception','interstellar'],W=5.3,H=1.92,geo=new T.PlaneGeometry(W,H,60,1),Z=x=>Math.sin(x*1.15)*.22;{const p=geo.attributes.position;for(let i=0;i<p.count;i++)p.setZ(i,Z(p.getX(i)))}
 const strip=new T.Mesh(geo,flat(art(1590,576,(c,w,h)=>{c.fillStyle='#24211e';c.fillRect(0,0,w,h);c.fillStyle='#f3eee2';for(let i=0;i<32;i++){c.beginPath();c.roundRect(12+i*50,16,26,34,7);c.roundRect(12+i*50,h-50,26,34,7);c.fill()}
  pick.forEach((k,i)=>cover(c,k,14+i*316,66,298,h-132))}),{side:T.DoubleSide}));
 at(strip,0,FLOOR+H/2+.08,0);g.add(strip);
 const X=i=>-W/2+W/5*(i+.5),top=FLOOR+H+.08;
 const title=card(2.5,.5,.24,'#8fe3c4',(c,w,h)=>txt(c,'Nolan in a month',w/2,h/2+4,70,INK,700,'center'));at(title,.05,.2,.1);g.add(title);
 const checks=[0,1,2].map(i=>{const m=tick();at(m,X(i)+.24,FLOOR+.5,Z(X(i))+.16);g.add(m);return m});
 const pals=[['mia',0xff86ac,0,1],['leo',0xe9b44c,0,2],['You',0xf3eee2,1,3]].map(([n,c,from,to],i)=>{const m=mini(c),tag=card(.24+n.length*.13,.27,.12,IV,(q,w,h)=>txt(q,n,w/2,h/2+3,48,INK,700,'center'),.04);g.add(m,tag);return{m,tag,from,to,i}});
 const prize=new T.Group(),gold=new T.MeshPhysicalMaterial({color:0xf5b52a,metalness:1,roughness:.2,envMapIntensity:1.5});prize.add(new T.Mesh(new T.TorusGeometry(.48,.085,20,64),gold));for(let i=0;i<8;i++){const b=new T.Mesh(small,gold),r=i/8*TAU;b.scale.setScalar(.09);b.position.set(Math.cos(r)*.6,Math.sin(r)*.6,0);prize.add(b)}
 const face=mini(0xf3eee2);face.scale.setScalar(.24);face.position.y=-.06;prize.add(face);g.add(prize);
 return(t,a)=>{strip.scale.x=glide(t,.1,.9)||.001;title.scale.setScalar(pop(t,.4));checks.forEach((m,i)=>{m.scale.setScalar(pop(t,1+i*.45,.5));m.rotation.y=spin(t,1+i*.45)});
  pals.forEach(({m,tag,from,to,i})=>{const s=pop(t,.6+i*.12),q=T.MathUtils.clamp((t-1.2-i*.3)/.55,0,to-from),k=Math.floor(q),f=q-k,e=f*f*(3-2*f),x=X(from+k+e)+(from===0&&k+e<1?(i?.22:-.22)*(1-k-e):0),y=top+.25+Math.sin(f*Math.PI)*.45;m.scale.setScalar(.24*s);m.position.set(x,y,Z(x));m.rotation.z=-Math.sin(f*TAU)*.2;tag.scale.setScalar(s);tag.position.set(x,y+.62,Z(x)+.05)});
  prize.scale.setScalar(pop(t,2.3,.8));prize.position.set(X(4),top+.76+Math.sin(a*1.7)*.05,Z(X(4)));prize.rotation.y=(1-glide(t,2.3,1.4))*7+Math.sin(a*1.1)*.4}});

/* 4. A take: the card, its film, and the feelings that jump out of it */
stageFor(g=>{
 const k=card(4.1,2.3,.2,IV,(c,w,h)=>{c.fillStyle='#e9b44c';c.beginPath();c.arc(490,120,46,0,TAU);c.fill();c.fillStyle=INK;for(const x of[474,506]){c.beginPath();c.ellipse(x,120,7,14,0,0,TAU);c.fill()}
  txt(c,'noir_fan',560,100,42,INK);txt(c,'just watched La La Land',560,148,38,GREY,400);txt(c,'I still think about',444,274,74,INK,700);txt(c,'that last shot.',444,358,74,INK,700);txt(c,'Felt',444,560,44,GREY,400)},.16);
 at(k,.1,-1.95,0);g.add(k);const p=film('lalaland',1.25);at(p,-1.32,.02,.26);p.rotation.z=.05;k.add(p);
 const heart=new T.Shape();heart.moveTo(0,-.9);heart.bezierCurveTo(-1.5,.1,-.9,1.1,0,.45);heart.bezierCurveTo(.9,1.1,1.5,.1,0,-.9);
 const tear=new T.Shape();tear.moveTo(0,1);tear.bezierCurveTo(.25,.4,.72,.1,.72,-.3);tear.bezierCurveTo(.72,-1.15,-.72,-1.15,-.72,-.3);tear.bezierCurveTo(-.72,.1,-.25,.4,0,1);
 const star=new T.Shape();for(let i=0;i<10;i++){const r=i%2?.44:1,a=i/10*TAU+Math.PI/2;star[i?'lineTo':'moveTo'](Math.cos(a)*r,Math.sin(a)*r)}star.closePath();
 const feels=[[heart,0xff3f66],[tear,0x3aa2ff],[star,0xffc02e]].map(([s,c])=>{const m=solid(s,.34,gloss(c),.1);m.geometry.center();k.add(m);return m});
 return(t,a)=>{k.rotation.set(-.03,-.2*glide(t)+.05*Math.sin(a*.8),0);k.scale.setScalar(1.2*pop(t,.1));p.scale.setScalar(pop(t,.45));
  feels.forEach((f,i)=>{const d=.9+i*.22;f.scale.setScalar(.25*pop(t,d,.7));f.position.set(.42+i*.6,-.74+Math.sin(T.MathUtils.clamp((t-d)/.7,0,1)*Math.PI)*.8,.3);f.rotation.y=(1-glide(t,d,1.2))*6+Math.sin(a*1.6+i)*.35})}});

/* 5. A topic becomes a debate: two teams push one bar */
stageFor(g=>{
 const p=film('diehard',1.4);g.add(p);
 const q=card(3.55,1.12,.22,IV,(c,w,h)=>{txt(c,'Is Die Hard',54,112,100,INK,700);txt(c,'a Christmas film?',54,222,100,INK,700)});g.add(q);
 const say=(s,c,x,y)=>{const b=card(3.05,.48,.22,c,(k,w,h)=>txt(k,s,w/2,h/2+4,60,INK,600,'center'));at(b,x,y,.1);g.add(b);return b};
 const r1=say('It’s set on Christmas Eve','#8cc9ff',.62,-1.38),r2=say('It came out in July','#ffb27a',1.12,-1.95);
 const L=5.1,by=-3.17,half=(c,s)=>{const h=new T.Group(),b=slab(1,.6,.14,.3,gloss(c,{emissive:c,emissiveIntensity:.2}));b.position.x=s*.5;h.add(b);h.position.set(-s*L/2,by,.1);g.add(h);return h};
 const yes=half(0x2f97ff,1),no=half(0xff7a2e,-1);
 const word=(s,x,al)=>{const m=new T.Mesh(new T.PlaneGeometry(1.2,.6),flat(art(360,180,(c,W,H)=>txt(c,s,al==='left'?20:W-20,H/2+4,96,INK,700,al)),{transparent:true,depthWrite:false}));at(m,x,by,.16);m.renderOrder=3;g.add(m);return m};
 const w1=word('Yes',-1.85,'left'),w2=word('No',1.85,'right');
 const team=[...Array(6)].map((_,i)=>{const m=mini(i<3?[0x8cc9ff,0xf3eee2,0x5fb2ff][i]:[0xffb27a,0xe9b44c,0xff8c4a][i-3]);g.add(m);return m});
 return(t,a)=>{p.scale.setScalar(pop(t,.1));p.position.set(-1.82,-1.1,.05);p.rotation.y=.22+Math.sin(a*.8)*.06;q.scale.setScalar(pop(t,.35));q.position.set(.82,-.55,.12);r1.scale.setScalar(pop(t,1.2));r2.scale.setScalar(pop(t,1.8));
  const f=.5+(t>1.2?.13*Math.sin((t-1.2)*2.3):0)*glide(t,1.2),k=glide(t,.6);yes.scale.set(L*f*k||.001,1,1);no.scale.set(L*(1-f)*k||.001,1,1);const edge=-L/2+L*f;
  w1.visible=w2.visible=k>.6;
  team.forEach((m,i)=>{const s=i<3?-1:1,n=i%3;m.scale.setScalar(.2*pop(t,.9+n*.12));m.position.set(edge+s*(.27+n*.5),by+.52+Math.abs(Math.sin(a*5+n*1.3+(s>0?.7:0)))*.07,.05);m.rotation.set(0,-s*.75,s*.18)})}});

/* 6. A chat where takes and topics are shared as cards */
stageFor(g=>{
 const row=(who,x,y,o)=>{const r=new T.Group();at(r,x,y,0);r.add(o);if(who){const m=mini(who);m.scale.setScalar(.2);at(m,-o.userData.w/2-.36,-.02,.02);r.add(m)}g.add(r);return r};
 const box=(w,h,bg,d)=>{const c=card(w,h,.2,bg,d);c.userData.w=w;return c};
 const rows=[
  row(0xff86ac,-.72,-.2,box(3,.52,'#ffc2d4',(c,w,h)=>txt(c,'Did you watch Parasite?',w/2,h/2+4,70,INK,600,'center'))),
  row(0,1.35,-.82,box(2.4,.52,IV,(c,w,h)=>txt(c,'Just finished it',w/2,h/2+4,70,INK,600,'center'))),
  row(0,.85,-1.78,box(3.4,1.2,IV,(c,w,h)=>{cover(c,'parasite',0,0,240,h);txt(c,'Shared a take',280,76,50,GREY,400);txt(c,'I did not see',280,170,84,INK,700);txt(c,'that coming.',280,264,84,INK,700)})),
  row(0xff86ac,-.27,-2.94,box(3.9,.94,'#ffc2d4',(c,w,h)=>{txt(c,'Shared a topic',48,74,50,'#5a3a45',400);txt(c,'Who is the real parasite?',48,176,82,INK,700)}))];
 const heart=new T.Shape();heart.moveTo(0,-.9);heart.bezierCurveTo(-1.5,.1,-.9,1.1,0,.45);heart.bezierCurveTo(.9,1.1,1.5,.1,0,-.9);const hm=solid(heart,.34,gloss(0xff3f66),.1);hm.geometry.center();g.add(hm);
 return(t,a)=>{rows.forEach((r,i)=>{const d=.15+i*.62,k=pop(t,d,.6);r.scale.setScalar(k);r.position.z=(1-glide(t,d,.6))*1.4+.04*i;r.rotation.y=Math.sin(a*.8+i*.9)*.05});
  hm.scale.setScalar(.24*pop(t,2.7));hm.position.set(2.5,-2.36,.35);hm.rotation.y=spin(t,2.7)+Math.sin(a*1.5)*.4}});

/* 7. The name, with real films circling it */
stageFor(g=>{
 const map=art(1400,560,(c,w,h)=>{const k=Math.min(1340/888.6,500/215.6);c.translate(w/2,h/2);c.scale(k,k);c.translate(-814.3,-280.2);c.fillStyle='#fff';c.fill(new Path2D(WORDMARK),'nonzero')}),name=new T.Group(),pl=new T.PlaneGeometry(4.9,1.96);
 for(let i=0;i<12;i++){const f=i===11,m=new T.Mesh(pl,flat(map,{alphaTest:.5,color:f?0xffffff:new T.Color('#7a5ce0').multiplyScalar(.35+i*.05)}));m.position.z=-.36+i*.033;name.add(m)}
 at(name,0,FLOOR+.86,1.1);g.add(name);
 const keys=['darkknight','pulp','dune2','spirited','matrix','lalaland','inception','budapest'],ring=keys.map(k=>{const p=film(k,1.02);g.add(p);return p});
 return(t,a)=>{name.scale.setScalar(pop(t,.15,.8));name.rotation.y=Math.sin(a*.7)*.14;ring.forEach((p,i)=>{const r=i/keys.length*TAU+a*.32;p.scale.setScalar(pop(t,.35+i*.07));p.position.set(Math.sin(r)*2.55,-1.3+Math.sin(a*1.1+i*1.7)*.1,-1.5+Math.cos(r)*1.25);p.rotation.y=Math.sin(r)*.55})}});

/* The floor hides most of the mirrored copy, which leaves a reflection. */
const floor=new T.Mesh(new T.PlaneGeometry(60,16),new T.MeshBasicMaterial({color:0,transparent:true,opacity:.84,depthWrite:false}));floor.rotation.x=-Math.PI/2;floor.position.set(0,FLOOR,4.6);floor.renderOrder=4;scene.add(floor);
for(const o of[beam,dust,rays,halo,flare,pool])o.renderOrder=5;   // light is drawn after the floor, so the floor never cuts it
Promise.all(['400','600','700'].map(w=>document.fonts.load(w+' 60px "IBM Plex Sans"'))).then(()=>{redraw.forEach(d=>d());dirty=true}).catch(()=>{});

/* ---------- Cinema filters: the finished picture is copied and put through one film shader ---------- */
const V=(...v)=>new T.Vector3(...v);
/* 35mm: grain, soft glow, a wide lens flare, worn film. low / high tint the shadows and highlights. */
const LOOK={grain:.12,vig:.65,fringe:.006,glow:.75,streak:.85,sat:1.08,con:1.08,wear:.6,flick:.03,low:V(-.018,.012,.034),high:V(.06,.02,-.055)};
const fxU={img:{value:null},t:{value:0},px:{value:new T.Vector2(1,1)},cut:{value:0},lampAt:{value:new T.Vector2(.5,.6)},leak:{value:new T.Color()}};
for(const[k,v]of Object.entries(LOOK))fxU[k]={value:v};
const fxCam=new T.OrthographicCamera(-1,1,1,-1,0,1),fxScene=new T.Scene();
fxScene.add(new T.Mesh(new T.PlaneGeometry(2,2),new T.ShaderMaterial({uniforms:fxU,depthTest:false,depthWrite:false,toneMapped:false,
vertexShader:'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}',
fragmentShader:`uniform sampler2D img;uniform float t,cut,grain,vig,fringe,glow,streak,sat,con,wear,flick;uniform vec2 px,lampAt;uniform vec3 low,high,leak;varying vec2 u;
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
vec3 hot(vec2 p,float l){vec3 c=textureLod(img,p,l).rgb;return c*smoothstep(.32,.95,max(c.r,max(c.g,c.b)));}
void main(){
 float f=floor(t*18.);vec2 p=u;
 p.y+=cut*cut*.05*sin(cut*22.);                                   // the frame slips in the gate on a cut
 p+=(vec2(h(vec2(f,1.)),h(vec2(f,2.)))-.5)*wear*1.6/px;            // and never sits quite still
 vec2 m=p-.5;float r=dot(m,m);vec2 o=m*r*fringe*6.;
 vec3 c=vec3(texture2D(img,p+o).r,texture2D(img,p).g,texture2D(img,p-o).b);
 if(glow>0.){vec3 g=vec3(0.);for(int i=0;i<8;i++){float a=float(i)*.785+.3;vec2 d=vec2(cos(a),sin(a))*vec2(px.y/px.x,1.);g+=hot(p+d*.018,3.)+hot(p+d*.05,5.)*.8;}c+=g/16.*glow*(1.-c*.75);}
 if(streak>0.){vec2 a=vec2(px.x/px.y,1.),d=(p-lampAt)*a;           // a wide lens flares sideways from the lamp
  float k=exp(-abs(d.y)*150.)*exp(-abs(d.x)*2.6)*.75+exp(-abs(d.y)*34.)*exp(-abs(d.x)*5.)*.22;c+=k*streak*mix(vec3(.35,.65,1.),leak,.45)*(1.-c*.8);
  vec2 v=vec2(.5)-lampAt;for(int i=0;i<4;i++){float n=float(i);vec2 q=lampAt+v*(.55+n*.62);float e=length((p-q)*a),R=.022+.02*mod(n*1.7,2.3);c+=(smoothstep(R,R*.82,e)*.05+smoothstep(R*.1,0.,abs(e-R*.92))*.05)*streak*mix(leak,vec3(.4,.8,1.),n*.3)*(1.-c);}}
 float y=dot(c,vec3(.3,.59,.11));c=mix(vec3(y),c,sat);c=(c-.5)*con+.5+(con-1.)*.25;
 c+=mix(low,high,smoothstep(0.,.8,y))*smoothstep(0.,.12,y+.05);
 c*=1.-vig*smoothstep(.1,.62,r);
 float s1=h(vec2(floor(t*2.2),7.)),s2=h(vec2(floor(t*3.1),9.));    // scratches and dust
 float line=smoothstep(1.4/px.x,0.,abs(u.x-s1))*step(.45,h(vec2(floor(t*2.2),3.)))+smoothstep(1./px.x,0.,abs(u.x-s2))*step(.6,h(vec2(floor(t*3.1),4.)));
 c+=line*wear*.16*(.5+.5*h(vec2(floor(u.y*40.),f)));
 for(int i=0;i<3;i++){float n=float(i);vec2 q=vec2(h(vec2(f,n+11.)),h(vec2(f,n+21.)));vec2 e=(u-q)*vec2(px.x/px.y,1.);float on=step(.72,h(vec2(f,n+31.)));c+=on*wear*.45*smoothstep(.0045,.0015,length(e*vec2(1.,.6+h(vec2(f,n)))));}
 float side=smoothstep(.75,0.,length((u-vec2(1.05,.6))*vec2(.9,.7)))+.7*smoothstep(.6,0.,length((u-vec2(-.08,.3))*vec2(1.,.7)));
 c+=cut*side*mix(leak,vec3(1.,.45,.15),.45)*.75;                   // light leaks in between two scenes
 float n=h(floor(u*px/1.5)+vec2(mod(f,61.)*3.7,mod(f,53.)*5.1))-.5;c+=n*grain*(1.25-.7*y);
 c*=1.-flick*h(vec2(f,5.));
 gl_FragColor=vec4(clamp(c,0.,1.),1.);}`})));
let shotTex=null;const lampOn=new T.Vector3();const zero=new T.Vector2();
function draw(){
 ren.render(scene,cam);
 const w=ren.domElement.width,h=ren.domElement.height;
 if(!shotTex||shotTex.image.width!==w||shotTex.image.height!==h){shotTex?.dispose();shotTex=new T.FramebufferTexture(w,h);shotTex.generateMipmaps=true;shotTex.minFilter=T.LinearMipmapLinearFilter;shotTex.magFilter=T.LinearFilter;fxU.img.value=shotTex;fxU.px.value.set(w,h)}
 ren.copyFramebufferToTexture(zero,shotTex);ren.render(fxScene,fxCam);
}
function filters(dt,colour,since){
 fxU.leak.value.copy(colour);cam.updateMatrixWorld();lampOn.copy(tip).project(cam);fxU.lampAt.value.set(lampOn.x*.5+.5,lampOn.y*.5+.5);
 fxU.cut.value=still?0:Math.max(0,1-since/.8);fxU.t.value=still?1:fxU.t.value+dt;
}

/* ---------- Layout ---------- */
let W=0,H=0,narrow=1;
function size(){W=box.clientWidth;H=box.clientHeight;const px=ren.getPixelRatio();if(ren.domElement.width!==Math.floor(W*px)||ren.domElement.height!==Math.floor(H*px))ren.setSize(W,H,false);const a=W/H;cam.aspect=a;
 const t=Math.tan(Math.PI/12),capt=CAP/H,vis=(CAP?8.5:8.1)/(1-capt),d=Math.max(vis/2/t,5.7/2/(t*a)),view=2*d*t;
 cam.userData={y:.25-view*capt/2,d};cam.updateProjectionMatrix();dirty=true;if(cam.position.z)draw()}
const ro=new ResizeObserver(size);ro.observe(box);size();

/* ---------- Pointer: the bee watches it over the whole sign-in page ---------- */
const look=new T.Vector2(),aim=new T.Vector2();let lastMove=-9e9;
const seePointer=e=>{const r=window.frameElement?.getBoundingClientRect()??{left:0,top:0};aim.set(T.MathUtils.clamp((e.clientX-r.left)/W*2-1,-1,1),T.MathUtils.clamp(-((e.clientY-r.top)/H*2-.7),-1,1));lastMove=performance.now();dirty=true};
parent.addEventListener('pointermove',seePointer);addEventListener('pagehide',()=>parent.removeEventListener('pointermove',seePointer));
const off=(i,c)=>{let d=(i-c)%S;if(d>S/2)d-=S;if(d<-S/2)d+=S;return d};

/* ---------- Frame ---------- */
let sinceCut=9,slow=0,power=.5,cur=0,last=performance.now(),time=0,closed=[0,0],seen=-1e9;
const tint=new T.Color(story[0].c),goal=new T.Color(),white=new T.Color(1,1,1),warm=new T.Color(),tip=new T.Vector3(),to=new T.Vector3(...story[0].to),pos=new T.Vector3(...story[0].bee,0),want=new T.Vector3(),dir=new T.Vector3(),vel=new T.Vector3(),downY=new T.Vector3(0,-1,0),side=new T.Vector3(),fwd=new T.Vector3();
function frame(now){
 requestAnimationFrame(frame);
 const gap=now-last,dt=Math.min(.05,gap/1000);last=now;
 /* A device that can't keep up draws fewer pixels. */
 if(gap>25&&gap<120)slow++;else if(slow>0)slow-=.5;if(slow>50&&ren.getPixelRatio()>1){slow=0;ren.setPixelRatio(Math.max(1,ren.getPixelRatio()*.75));size()}
if(still&&!dirty)return;dirty=false;
 if(!still)time+=dt;
 if(playing){since+=dt;if(since>HOLD)go(1)}
 const ease=k=>still?1:1-Math.exp(-dt*k),a=time,s=story[idx()];
 if(seen!==target){sets[idx()].t=still?20:seen<0?1.2:0;if(seen>-1e8)sinceCut=0;seen=target}
 cur+=(target-cur)*ease(4.2);tint.lerp(goal.set(s.c),ease(3.5));warm.copy(tint).lerp(white,.35);
 if(now-lastMove>3000&&!still)aim.set(T.MathUtils.clamp((s.to[0]-s.bee[0])*.5+Math.sin(a*.9)*.35,-1,1),-.45+Math.sin(a*.6)*.35);
 look.lerp(aim,ease(6));power+=((s.k||.8)-power)*ease(3);

 sets.forEach((z,i)=>{const d=off(i,cur),n=Math.abs(d),on=n<.97;z.g.visible=z.wrap.visible=on;if(!on)return;if(i===idx())z.t+=dt;
  z.g.position.set(d*11,0,-n*3);z.g.rotation.y=-d*.7;z.up(z.t,a);z.wrap.position.set(0,FLOOR*2,0);
  for(const[o,m]of z.pairs){m.position.copy(o.position);m.quaternion.copy(o.quaternion);m.scale.copy(o.scale);if(o!==z.g)m.visible=o.visible}});

 want.set(s.bee[0]*(W/H<1.2?.3:1),s.bee[1],0);vel.copy(want).sub(pos);pos.lerp(want,ease(3));to.lerp(goalTo.set(...s.to),ease(3));
 bee.scale.setScalar(.68);bee.position.set(pos.x+Math.sin(a*.7)*.1,pos.y+Math.sin(a*1.5)*.09,.1);
 bee.rotation.set(.04+Math.sin(a*1.1)*.03,look.x*.3+Math.sin(a*.5)*.1,T.MathUtils.clamp(-vel.x*.22,-.5,.5)+(to.x-pos.x)*.09+Math.sin(a*.7+1)*.04);
 head.rotation.set(-look.y*.2,look.x*.32,-look.x*.06);
 const b=(a+1)%4.3,wink=!still&&b<.16?Math.abs(b-.08)/.08:1;closed.forEach((c,i)=>closed[i]+=(eyesShut[i]-c)*ease(14));
 eyes.forEach((e,i)=>{const s=i?1:-1,x=.46*s+look.x*.1,y=-.01+look.y*.08,z=.98*Math.sqrt(Math.max(0,1-(x/1.18)**2-(y/.98)**2));
  e.position.set(x,y,z+.005);e.rotation.set(-y*.8,Math.atan2(x/1.39,z/.96),0);e.scale.set(1,Math.max(.06,wink*(1-closed[i])),1);e.visible=closed[i]<.8;
  const l=lids[i];l.visible=closed[i]>=.8;l.position.set(x,y+.08,z+.02);l.rotation.set(0,e.rotation.y,Math.PI*1.1)});
 wings.forEach(({h,s,k})=>{h.rotation.y=s*(-.28+(still?0:Math.sin(a*34*k)*.42));h.rotation.z=s*Math.sin(a*34*k)*.05});
 bee.updateMatrixWorld();lamp.getWorldPosition(tip);

 const pulse=1+Math.sin(a*2.3)*.06;
 lampMat.color.copy(warm).lerp(white,.6);
 halo.position.set(bee.position.x,bee.position.y-.5,-3);halo.material.color.copy(tint);halo.material.opacity=.5*pulse;rays.position.set(bee.position.x,bee.position.y-.3,-3.2);rayU.c.value.copy(tint);rayU.t.value=a;
 flare.position.set(tip.x,tip.y,.5);flare.material.color.copy(warm);flare.scale.setScalar(1.9*pulse);
 pool.position.set(0,FLOOR,.4);pool.material.color.copy(tint);
 rims.forEach((l,i)=>{l.color.copy(tint);l.position.x=pos.x+(i?3.4:-3.4)});under.color.copy(warm);under.position.set(tip.x,tip.y-.3,1.1);
 dir.set(to.x,FLOOR,to.z).sub(tip);const len=dir.length();dir.divideScalar(len);beam.position.copy(tip);beam.quaternion.setFromUnitVectors(downY,dir);beam.scale.set(1.15,len,1.15);beamU.c.value.copy(warm).multiplyScalar(power*pulse);beamU.t.value=a;
 side.crossVectors(dir,fwd.set(0,0,1)).normalize();fwd.crossVectors(side,dir);
 for(let i=0;i<D;i++){const[q,p,r,v]=ds[i],f=(q+a*.035*v)%1,R=(.1+f*1.75)*r,g=p+a*.25*v,c=Math.cos(g)*R,z=Math.sin(g)*R;dp[i*3]=tip.x+dir.x*f*len+side.x*c+fwd.x*z;dp[i*3+1]=tip.y+dir.y*f*len+side.y*c+fwd.y*z;dp[i*3+2]=tip.z+dir.z*f*len+side.z*c+fwd.z*z+.3}
 dg.attributes.position.needsUpdate=true;dust.material.color.copy(warm);

 const{y,d}=cam.userData;cam.position.set(Math.sin(a*.25)*.5+look.x*.25,y+.7,d);cam.lookAt(0,y,0);
 sinceCut+=dt;filters(dt,tint,sinceCut);draw();
}
const goalTo=new T.Vector3();
frame(performance.now());tell('ready');
}
const pics={};
Promise.all(Object.entries(COVERS).map(([k,[,,src]])=>new Promise((ok,no)=>{const i=pics[k]=new Image();i.onload=ok;i.onerror=()=>no(new Error('cover '+k));i.src=src}))).then(start).catch(e=>{console.error(e);tell('failed')});
}
