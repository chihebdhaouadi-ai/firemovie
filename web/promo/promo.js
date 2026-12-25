/*
 * The picture on the sign-in page: strips of 35mm film run up and down on both
 * sides, and between them, out of one violet light, come the BFilm logo and
 * then a few things people do here.
 *
 * The app (login_promo.dart) talks to it with postMessage:
 *   in   {promo:'go',scene:2}  {promo:'play',on:false}
 *   out  {promo:'ready'}  {promo:'scene',scene:2}  {promo:'failed'}
 * Keep the order and HOLD in step with PromoScene in promo_stage.dart. The phone
 * apps play assets/promo/login_promo.mp4, a recording of this page made with
 * tool/promo_record/ (?rec=1 hands the clock to window.promoStep).
 */
{
const Q=new URLSearchParams(location.search),CAP=+Q.get('cap')||0,REC=Q.has('rec');
const TAU=Math.PI*2,still=!REC&&matchMedia('(prefers-reduced-motion: reduce)').matches;
const tell=(promo,more)=>parent!==self&&parent.postMessage({promo,...more},location.origin);
/* The word of the logo (assets/lottie/bfilm_logo_*.json), overlaps joined. */
const WORDMARK='M538 284.7C542.7 285.8 546.9 287.2 550.7 288.9C560.6 293.2 567.9 299.1 572.8 306.6C577.6 314.1 580 322.9 580 332.9C580 343.4 577.6 352.9 572.7 361.2C567.9 369.5 560.6 376.1 550.9 380.8C541.2 385.6 529.1 388 514.6 388L370 388L385.1 287.4L370 192L509.4 192C527.6 192 541.7 196.2 551.8 204.7C561.9 213.1 566.9 224.8 566.9 239.7C566.9 248 565 255.8 561.2 263.3C557.4 270.8 551.3 277.1 542.8 282.2C541.3 283.1 539.7 283.9 538 284.7ZM963.3 238.7L1016.7 238.7L1021.7 269.1C1022 268.6 1022.4 268 1022.7 267.4C1029.2 256.5 1037.2 248.3 1046.7 242.8C1056.2 237.2 1066.7 234.4 1078 234.4C1091.7 234.4 1103.4 237.3 1113 243C1122.6 248.7 1129.9 256.8 1135 267.3C1135.6 268.5 1136.1 269.8 1136.7 271.1C1137.3 269.8 1138 268.6 1138.7 267.4C1145.1 256.5 1153 248.3 1162.6 242.8Q1176.8 234.4 1193.8 234.4C1207.5 234.4 1219.2 237.3 1228.9 243C1238.6 248.7 1246 256.8 1251 267.3C1256.1 277.8 1258.6 290.2 1258.6 304.5L1258.6 388L1205.2 388L1205.2 312.3C1205.2 301.1 1202.6 292.5 1197.6 286.6C1192.5 280.8 1185.1 277.8 1175.5 277.8C1168.7 277.8 1162.9 279.4 1157.9 282.5C1152.9 285.6 1149.1 290 1146.5 295.8C1143.9 301.5 1142.5 308.3 1142.5 316.2L1142.5 388L1089.1 388L1089.1 312.3C1089.1 301.1 1086.6 292.5 1081.5 286.6C1076.5 280.8 1069.1 277.8 1059.5 277.8C1052.7 277.8 1046.8 279.4 1041.9 282.5C1036.9 285.6 1033.1 290 1030.5 295.8C1027.8 301.5 1026.5 308.3 1026.5 316.2L1026.5 388L973.1 388L973.1 290.3ZM780.1 192L780.1 237.8L660.9 237.8L660.9 272.2L775.3 272.2L775.3 318.1L660.9 318.1L660.9 388L606.6 388L606.6 192ZM887.5 186.8L940.9 186.8L940.9 388L887.5 388ZM804.6 236.4L831.4 241.7L858.1 236.4L858.1 388L804.6 388ZM427.3 350.1L500.2 350.1C508 350.1 514.1 348.2 518.4 344.4C522.8 340.6 525 335.2 525 328.4C525 321.7 522.6 316.3 517.9 312.1C513.1 308 506.1 305.9 496.9 305.9L434.1 305.9L427.3 350.1ZM489.5 268.9C495.9 268.9 501.3 267 505.6 263.3C509.8 259.6 512 254.5 512 248C512 242.8 510.1 238.4 506.4 235C502.7 231.6 497.4 229.9 490.6 229.9L427.5 229.9L433.9 268.9L489.5 268.9ZM831.3 224.2C822.1 224.2 814.6 221.9 808.8 217.2C803.1 212.6 800.2 206.3 800.2 198.3C800.2 190.4 803.1 184.1 808.8 179.4C814.6 174.7 822.1 172.4 831.3 172.4C840.8 172.4 848.4 174.7 854 179.4C859.7 184.1 862.5 190.4 862.5 198.3C862.5 206.3 859.7 212.6 854 217.2C848.4 221.9 840.8 224.2 831.3 224.2Z';

const S=6,HOLD=7;                     // the logo and five scenes, seconds each
let target=0,playing=!still,since=0,dirty=true;
const idx=()=>((target%S)+S)%S;
function go(n){if(!n)return;target+=n;since=0;dirty=true;tell('scene',{scene:idx()})}
addEventListener('message',({data:d,origin})=>{if(origin!==location.origin||!d?.promo)return;
 if(d.promo==='go')go(d.scene-idx());else if(d.promo==='play')playing=!still&&d.on;dirty=true});

function start(){
const T=THREE,box=document.body,V=(...v)=>new T.Vector3(...v),clamp=T.MathUtils.clamp;
const ren=new T.WebGLRenderer({antialias:true,powerPreference:'high-performance',preserveDrawingBuffer:REC});
ren.setPixelRatio(REC?+Q.get('rec'):Math.min(devicePixelRatio,2));ren.toneMapping=T.ACESFilmicToneMapping;
box.prepend(ren.domElement);
const scene=new T.Scene();scene.background=new T.Color(0);
const cam=new T.PerspectiveCamera(30,1,.1,80);
const glide=(t,d=0,len=1)=>1-(1-clamp((t-d)/len,0,1))**4;       // arrives fast, settles slowly
const swell=(t,d=0,len=1)=>T.MathUtils.smootherstep(t,d,d+len);

/* What the glass and the logo reflect: a dark studio with white and violet panels. */
{const s=new T.Scene(),panel=(x,y,z,w,h,c,k)=>{const m=new T.Mesh(new T.PlaneGeometry(w,h),new T.MeshBasicMaterial({color:new T.Color(c).multiplyScalar(k),side:T.DoubleSide}));m.position.set(x,y,z);m.lookAt(0,0,0);s.add(m)};
 panel(0,6,5,9,2,0xffffff,7);panel(-7,1,2,1.2,8,0xffffff,5);panel(7,1,2,1.2,8,0xb99bff,6);panel(0,-6,3,9,2,0x5a3bff,4);panel(0,0,-7,7,7,0x8a5cff,3);
 const p=new T.PMREMGenerator(ren);scene.environment=p.fromScene(s,.02).texture}

/* ---------- The light: a white core, violet haze, fine rays and thin rainbow streaks ---------- */
const lightU={t:{value:0},core:{value:0},power:{value:0}};
const light=new T.Mesh(new T.PlaneGeometry(26,26),new T.ShaderMaterial({uniforms:lightU,transparent:true,depthWrite:false,blending:T.AdditiveBlending,
 vertexShader:'varying vec2 p;void main(){p=position.xy;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
 fragmentShader:`uniform float t,core,power;varying vec2 p;
float h(vec3 q){q=fract(q*.1031);q+=dot(q,q.zyx+31.32);return fract((q.x+q.y)*q.z);}
float n(vec3 q){vec3 i=floor(q),f=fract(q);f=f*f*(3.-2.*f);
 return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
vec3 prism(float x){vec3 c=clamp(abs(mod(x*6.+vec3(0.,4.,2.),6.)-3.)-1.,0.,1.);return c*c*(3.-2.*c);}
vec3 streak(float a,float len,float w){vec2 d=vec2(cos(a),sin(a));float s=abs(dot(p,d)),o=abs(p.x*d.y-p.y*d.x);
 float fade=exp(-s/len)*smoothstep(.1,.9,s);w*=.55+.45*exp(-s*.5);
 vec3 c=mix(vec3(1.),prism(.02+s*.42),smoothstep(.7,1.7,s));
 return c*exp(-o*o/(w*w))*fade*2.9+vec3(.36,.2,1.)*exp(-o*6.)*fade*.4;}
void main(){float r=length(p);vec2 d=p/max(r,.001);
 float a=n(vec3(d*7.,t*.05)),b=n(vec3(d*21.,t*.08+9.)),f=n(vec3(d*46.,4.));
 float rays=pow(a,2.2)*.8+pow(b,3.)*.9+pow(f,4.)*.55;
 vec3 c=vec3(.11,.04,.6)*exp(-r*.95)*.95+vec3(.42,.2,1.)*exp(-r*1.35)*1.05;       // haze
 c+=mix(vec3(.8,.62,1.),vec3(.26,.13,.9),smoothstep(.4,3.6,r))*rays*exp(-r*.72)*1.2;
 c+=streak(.7854,2.1,.05)+streak(2.3562,2.1,.05)+streak(1.5708,1.4,.04)*.75+streak(0.,.8,.02)*vec3(.6,.25,.5)*.5;
 c+=core*(vec3(1.)*smoothstep(.56,.34,r)+vec3(.9,.8,1.)*exp(-r*r*1.9)*.9);
 c*=power*smoothstep(12.5,7.,r);gl_FragColor=vec4(c,1.);}`}));
light.position.z=-3.2;light.renderOrder=-5;scene.add(light);
/* The same light passing in front, only between two scenes. */
const glowTex=(()=>{const c=document.createElement('canvas');c.width=c.height=256;const g=c.getContext('2d'),r=g.createRadialGradient(128,128,0,128,128,128);
 for(let i=0;i<=16;i++){const q=i/16;r.addColorStop(q,`rgba(255,255,255,${(1-q)**2.4})`)}g.fillStyle=r;g.fillRect(0,0,256,256);return new T.CanvasTexture(c)})();
const veil=new T.Sprite(new T.SpriteMaterial({map:glowTex,color:0xc9b2ff,blending:T.AdditiveBlending,transparent:true,opacity:0,depthWrite:false,depthTest:false,toneMapped:false}));
veil.position.z=2.2;veil.renderOrder=9;scene.add(veil);

scene.add(new T.HemisphereLight(0xe9e2ff,0x1a1030,.55));
const key=new T.DirectionalLight(0xffffff,1.5);key.position.set(-3,5,7);scene.add(key);
const sweep=new T.PointLight(0xffffff,0,0,2);scene.add(sweep);
const rims=[-1,1].map(s=>{const l=new T.PointLight(0x9a6bff,46,0,2);l.position.set(3*s,1.5,-2.2);scene.add(l);return l});

/* ---------- Film strips ---------- */
const keys=Object.keys(COVERS),SW=1.36,TALL=11.5;
const cover=(c,k,x,y,w,h)=>{const i=pics[k],r=Math.max(w/i.width,h/i.height),sw=w/r,sh=h/r;c.drawImage(i,(i.width-sw)/2,(i.height-sh)/2,sw,sh,x,y,w,h)};
const stripU={shine:{value:0}};
function strip(from,n){const w=340,fh=392,H=fh*n,c=document.createElement('canvas');c.width=w;c.height=H;const g=c.getContext('2d');
 g.fillStyle='#07060c';g.fillRect(0,0,w,H);
 for(let i=0;i<n;i++)cover(g,keys[(from+i*4)%keys.length],45,i*fh+10,250,fh-20);
 /* The holes are cut out: the light behind shows through them. */
 g.globalCompositeOperation='destination-out';
 for(let y=0,s=fh/8;y<H/s;y++)for(const x of[10,w-34]){g.beginPath();g.roundRect(x,y*s+11,24,27,6);g.fill()}
 const map=new T.CanvasTexture(c);map.wrapT=T.RepeatWrapping;map.anisotropy=8;
 const u={map:{value:map},roll:{value:from*.137},side:{value:1},far:{value:0},...stripU},hv=H/w*SW;
 const m=new T.Mesh(new T.PlaneGeometry(SW,TALL),new T.ShaderMaterial({uniforms:u,transparent:true,
  vertexShader:'varying vec2 v;varying float y;void main(){v=uv;y=position.y;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
  fragmentShader:`uniform sampler2D map;uniform float roll,side,far,shine;varying vec2 v;varying float y;
void main(){vec4 c=texture2D(map,vec2(v.x,y/${hv.toFixed(4)}+roll));float e=side>0.?v.x:1.-v.x;       // e: 0 on the edge nearest the light
 float near=exp(-y*y*.09);vec3 k=c.rgb*mix(1.,.6,far)*(1.-.3*e)*(.42+.62*near);
 k+=vec3(.5,.34,1.)*(exp(-e*40.)*.8+exp(-(1.-e)*60.)*.2)*near*(1.-.6*far);
 float pic=step(.13,v.x)*step(v.x,.87);k+=vec3(.03,.02,.07)*(1.-pic);
 k=mix(vec3(.5,.36,1.)*(.16+.9*near)*(1.-.55*e)*(1.-.55*far),k,c.a);                       // light through the holes
 gl_FragColor=vec4(k*shine,1.);}`}));
 scene.add(m);return{m,u,hv}}
/* Two or three a side, inside to outside; neighbours always run against each other. */
const strips=[];for(let i=0;i<3;i++)for(const s of[-1,1]){const z=strip(i*2+(s>0?1:0)+(i?3:0),5);z.u.side.value=s;z.u.far.value=i/2;strips.push({...z,s,i,dir:(i%2?-1:1)*s})}

/* ---------- Building blocks ---------- */
const redraw=[];                                    // canvases drawn again once the font is in
function art(w,h,draw){const c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d'),x=new T.CanvasTexture(c);x.colorSpace=T.SRGBColorSpace;x.anisotropy=8;
 const d=()=>{g.clearRect(0,0,w,h);g.save();draw(g,w,h);g.restore();x.needsUpdate=true};d();redraw.push(d);return x}
const rr=(w,h,r)=>{const s=new T.Shape(),x=-w/2,y=-h/2;s.moveTo(x+r,y);s.lineTo(x+w-r,y);s.quadraticCurveTo(x+w,y,x+w,y+r);s.lineTo(x+w,y+h-r);s.quadraticCurveTo(x+w,y+h,x+w-r,y+h);s.lineTo(x+r,y+h);s.quadraticCurveTo(x,y+h,x,y+h-r);s.lineTo(x,y+r);s.quadraticCurveTo(x,y,x+r,y);return s};
const flat=(map,o)=>new T.MeshBasicMaterial({map,toneMapped:false,...o});
const solid=(shape,d,m,b=.03,seg=5)=>{const g=new T.ExtrudeGeometry(shape,{depth:d,bevelEnabled:true,bevelSize:b,bevelThickness:b,bevelSegments:seg,curveSegments:24});g.translate(0,0,-d/2);return new T.Mesh(g,m)};
/* The glass of the wings in the app icon: lit from behind, white at the rim with a thin rainbow in it. */
const glass=(tint=0x8a5cff,body=.34)=>new T.ShaderMaterial({uniforms:{tint:{value:new T.Color(tint)},body:{value:body},lit:{value:1}},transparent:true,depthWrite:false,
 vertexShader:'varying vec3 n,v;varying vec2 q;void main(){n=normalize(normalMatrix*normal);vec4 p=modelViewMatrix*vec4(position,1.);v=normalize(-p.xyz);q=position.xy;gl_Position=projectionMatrix*p;}',
 fragmentShader:`uniform vec3 tint;uniform float body,lit;varying vec3 n,v;varying vec2 q;
void main(){float f=1.-abs(dot(normalize(n),normalize(v)));
 vec3 rain=mix(vec3(.35,1.,.86),vec3(1.,.55,.85),smoothstep(-.6,.6,q.x+q.y));
 float edge=smoothstep(.42,.86,f),band=smoothstep(.1,.32,f)*(1.-smoothstep(.36,.6,f));
 vec3 m=normalize(n);vec3 c=mix(tint,vec3(1.),.14)*(.8+.35*m.y)+rain*band*.4;c=mix(c,vec3(1.),edge*.9);
 float s=pow(max(dot(m,normalize(vec3(-.35,.6,.72))),0.),38.);c+=s*.75;
 gl_FragColor=vec4(c*lit,clamp(body+band*.45+edge+s,0.,1.));}`});
/* A film cover as a thin glass-edged plate; its middle is 0,0. */
const prints={};for(const k of keys)prints[k]=art(380,562,g=>g.drawImage(pics[k],0,0,380,562));
const rim=glass(0xb99bff,.7);
function film(k,w){const h=w*1.48,g=new T.Group(),b=solid(rr(w-.03,h-.03,.05),.035,rim,.022,3);b.renderOrder=1;g.add(b);
 const fg=new T.ShapeGeometry(rr(w-.04,h-.04,.05),16),p=fg.attributes.position,u=fg.attributes.uv;for(let i=0;i<p.count;i++)u.setXY(i,p.getX(i)/w+.5,p.getY(i)/h+.5);
 for(const s of[1,-1]){const f=new T.Mesh(fg,flat(prints[k],{transparent:true}));f.position.z=s*.045;if(s<0)f.rotation.y=Math.PI;f.renderOrder=2;g.add(f)}
 return g}
const at=(o,x,y,z=0)=>{o.position.set(x,y,z);return o};
const pathShape=(pts,k)=>{const s=new T.Shape();pts.forEach(([c,...a])=>s[c](...a.map(v=>v*k)));return s};
const heart=k=>pathShape([['moveTo',0,-.92],['bezierCurveTo',-1.55,.08,-.95,1.12,0,.48],['bezierCurveTo',.95,1.12,1.55,.08,0,-.92]],k);
const drop=k=>pathShape([['moveTo',0,1.05],['bezierCurveTo',.3,.45,.72,.1,.72,-.35],['bezierCurveTo',.72,-1.15,-.72,-1.15,-.72,-.35],['bezierCurveTo',-.72,.1,-.3,.45,0,1.05]],k);
const bolt=k=>pathShape([['moveTo',.22,1.05],['lineTo',-.62,-.12],['lineTo',-.06,-.12],['lineTo',-.24,-1.05],['lineTo',.62,.2],['lineTo',.06,.2]],k);
const spark=k=>pathShape([['moveTo',0,1.05],['quadraticCurveTo',.16,.16,1.05,0],['quadraticCurveTo',.16,-.16,0,-1.05],['quadraticCurveTo',-.16,-.16,-1.05,0],['quadraticCurveTo',-.16,.16,0,1.05]],k);
const check=k=>pathShape([['moveTo',-.62,.02],['lineTo',-.4,.24],['lineTo',-.14,-.02],['lineTo',.42,.54],['lineTo',.64,.32],['lineTo',-.14,-.46]],k);

/* ---------- The logo: solid letters that stay in the middle of every scene ---------- */
const logo=new T.Group(),letters=[];scene.add(logo);
{const sp=new T.ShapePath(),re=/([MLCQZ])([^MLCQZ]*)/g,k=1/400,X=v=>(v-814.3)*k,Y=v=>(280.2-v)*k;let m;
 while(m=re.exec(WORDMARK)){const a=(m[2].match(/-?[\d.]+/g)||[]).map((v,i)=>i%2?Y(+v):X(+v));
  if(m[1]==='M')sp.moveTo(...a);else if(m[1]==='L')sp.lineTo(...a);else if(m[1]==='C')sp.bezierCurveTo(...a);else if(m[1]==='Q')sp.quadraticCurveTo(...a)}
 const face=new T.MeshPhysicalMaterial({color:0xffffff,metalness:.1,roughness:.24,clearcoat:1,clearcoatRoughness:.08,envMapIntensity:.6,emissive:0xf3eeff,emissiveIntensity:.95});
 const side=new T.MeshPhysicalMaterial({color:0x9a7bff,metalness:.9,roughness:.2,envMapIntensity:1.1});
 const all=sp.toShapes(false);
 for(const s of all){const g=new T.ExtrudeGeometry(s,{depth:.16,bevelEnabled:true,bevelSize:.007,bevelThickness:.014,bevelSegments:4,curveSegments:14});g.translate(0,0,-.08);g.computeBoundingBox();
  const l=new T.Mesh(g,[face,side]);letters.push({l,x:(g.boundingBox.min.x+g.boundingBox.max.x)/2});logo.add(l)}}

/* ---------- The scenes, each about 3.7 wide and 4 high around 0,0 ---------- */
const sets=[{g:new T.Group(),up(){},t:0}];           // 0 is the logo itself
const stage=build=>{const g=new T.Group();scene.add(g);sets.push({g,up:build(g),t:0})};

/* 1. A take: one film, and the feeling it left */
stage(g=>{
 const p=film('interstellar',1.75);g.add(p);
 const feel=[[drop(.19),0x4d8dff],[bolt(.2),0xff8a3d],[heart(.2),0xff2f62],[spark(.24),0x3fd8c8]].map(([s,c],i)=>{const m=solid(s,.02,glass(0xa684ff,.72),.075,10);m.renderOrder=3;g.add(m);return{m,c:new T.Color(c),i}});
 const base=new T.Color(0xa684ff);
 return(t,a)=>{p.rotation.y=(1-glide(t,.1,1.8))*-1.5+Math.sin(a*.35)*.13;
  const pick=swell(t,2.6,1.1);
  feel.forEach(({m,c,i})=>{const r=-1.05+i*.7+Math.sin(a*.3)*.05,k=glide(t,.7+i*.22,1.2),on=i===2?pick:0;
   m.position.set(T.MathUtils.lerp(Math.sin(r)*1.72,.72,on),T.MathUtils.lerp(-1.02+(i===0||i===3?.75:-.35)+Math.sin(a*.6+i*2)*.05,-.95,on),.55+on*.35);
   m.scale.setScalar(Math.max(.001,k*(1+on*.75-(i===2?0:pick*.18))));m.rotation.y=Math.sin(a*.5+i)*.35*(1-on)+(1-k)*3;
   m.material.uniforms.tint.value.copy(base).lerp(c,on);m.material.uniforms.body.value=.72+on*.23;m.material.uniforms.lit.value=1.25-(i===2?.25:pick*.3)})}});

/* 2. Top 5: they come out of the light from fifth to first */
stage(g=>{
 const num=n=>art(200,200,(c,w,h)=>{c.font='600 168px "IBM Plex Sans", sans-serif';c.fillStyle='#fff';c.textAlign='center';c.textBaseline='middle';c.fillText(n,w/2,h/2+8)});
 const row=[[1,0,1.3,.5,'godfather',0],[2,-.98,1.02,0,'spirited',.42],[3,.98,1.02,0,'darkknight',-.42],[4,-1.66,.8,-.6,'pulp',.62],[5,1.66,.8,-.6,'lalaland',-.62]].map(([n,x,w,z,k,r])=>{
  const o=new T.Group(),p=film(k,w);o.add(p);const d=new T.Mesh(new T.PlaneGeometry(w*.42,w*.42),flat(num(String(n)),{transparent:true,depthWrite:false}));d.renderOrder=4;at(d,0,-w*.74-w*.25,.06);o.add(d);g.add(o);return{o,x,z,r,n,d}});
 return(t,a)=>row.forEach(({o,x,z,r,n,d})=>{const k=glide(t,.15+(5-n)*.42,1.5);o.position.set(x*k,.3+(n===1?.12:n<4?0:-.06)+Math.sin(a*.5+n)*.025,z-(1-k)*2.4);o.rotation.y=r+(1-k)*1.2*(x<0?1:-1);o.scale.setScalar(Math.max(.001,k));d.material.opacity=swell(t,.9+(5-n)*.42,.8)})});

/* 3. Collections: each film turns over once and is marked as seen */
stage(g=>{
 const row=['matrix','oppenheimer','budapest'].map((k,i)=>{const o=new T.Group(),p=film(k,1.12);o.add(p);
  const b=new T.Group(),d=solid(new T.Shape().absarc(0,0,.2,0,TAU),.05,glass(0x7a4dff,.85),.03);d.renderOrder=3;const c=solid(check(.2),.03,new T.MeshBasicMaterial({color:0xffffff,toneMapped:false}),.008);c.position.z=.09;c.renderOrder=4;b.add(d,c);at(b,.42,-.72,.14);o.add(b);
  at(o,(i-1)*1.26,0,i===1?.3:0);g.add(o);return{o,p,b,i}});
 return(t,a)=>row.forEach(({o,p,b,i})=>{const k=glide(t,.1+i*.16,1.4),d=1.7+i*.95;o.position.y=.05+Math.sin(a*.5+i*1.4)*.03;o.rotation.y=(1-i)*.2;o.scale.setScalar(Math.max(.001,k));
  p.rotation.y=swell(t,d,1.3)*TAU;b.scale.setScalar(Math.max(.001,glide(t,d+.9,.8)))})});

/* 4. A challenge: two people, two rings; the outer one closes first */
stage(g=>{
 const p=['inception','getout','whiplash'].map(k=>{const f=film(k,1.36);g.add(f);return f});
 const ring=(r,w,m)=>{const q=new T.TorusGeometry(r,w,20,220);q.rotateY(Math.PI);q.rotateZ(-Math.PI/2);const o=new T.Mesh(q,m);g.add(o);return o};
 const faint=()=>new T.MeshBasicMaterial({color:0x7a55ff,transparent:true,opacity:.2,depthWrite:false,toneMapped:false});
 ring(1.86,.016,faint());ring(1.66,.016,faint());
 const you=ring(1.86,.04,new T.MeshPhysicalMaterial({color:0xffffff,emissive:0xe6dcff,emissiveIntensity:.8,roughness:.2,clearcoat:1}));
 const them=ring(1.66,.032,new T.MeshPhysicalMaterial({color:0x6be8d6,emissive:0x2fae9e,emissiveIntensity:.7,roughness:.2,clearcoat:1}));
 const tips=[0xffffff,0x9ffff0].map(c=>{const s=new T.Sprite(new T.SpriteMaterial({map:glowTex,color:c,blending:T.AdditiveBlending,transparent:true,depthWrite:false,toneMapped:false}));s.scale.set(.55,.55,1);g.add(s);return s});
 const tip=(k,r,s)=>{const e=Math.PI/2-k*TAU;s.position.set(Math.cos(e)*r,Math.sin(e)*r,.08);s.material.opacity=k>0&&k<1?1:0};
 for(const o of[you,them]){o.userData.u={value:0};o.material.onBeforeCompile=s=>{s.uniforms.arc=o.userData.u;s.vertexShader='varying float vA;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvA=uv.x;');s.fragmentShader='varying float vA;uniform float arc;\n'+s.fragmentShader.replace('void main() {','void main() {\nif(vA>arc)discard;')}}
 return(t,a)=>{g.rotation.y=Math.sin(a*.3)*.16;const y=swell(t,.7,3.9),f=swell(t,.9,5.2)*.78;you.userData.u.value=y;them.userData.u.value=f;tip(y,1.86,tips[0]);tip(f,1.66,tips[1]);
  /* The film changes as the race goes on. */
  const s=swell(t,1.9,1)+swell(t,3.5,1);p.forEach((q,i)=>{const d=s-i;q.visible=Math.abs(d)<.5;q.rotation.y=d*Math.PI;q.scale.setScalar(Math.max(.001,glide(t,.1,1.3)))})}});

/* 5. Talking about it: two bubbles over one film */
stage(g=>{
 const p=film('parasite',1.5);at(p,0,0,-.5);g.add(p);
 const bubble=(w,h,s)=>{const r=.24,x=w/2,y=h/2,q=new T.Shape();q.moveTo(-x+r,-y);
  if(s<0){q.lineTo(-x+.3,-y);q.lineTo(-x+.2,-y-.24);q.lineTo(-x+.62,-y)}else{q.lineTo(x-.62,-y);q.lineTo(x-.2,-y-.24);q.lineTo(x-.3,-y)}
  q.lineTo(x-r,-y);q.quadraticCurveTo(x,-y,x,-y+r);q.lineTo(x,y-r);q.quadraticCurveTo(x,y,x-r,y);q.lineTo(-x+r,y);q.quadraticCurveTo(-x,y,-x,y-r);q.lineTo(-x,-y+r);q.quadraticCurveTo(-x,-y,-x+r,-y);
  const o=new T.Group(),m=solid(q,.08,glass(s<0?0x7a4dff:0xc58bff,.72),.04);m.renderOrder=3;o.add(m);return o};
 const bar=(o,x,y,w)=>{const m=new T.Mesh(new T.ShapeGeometry(rr(w,.075,.037),8),new T.MeshBasicMaterial({color:0xffffff,transparent:true,opacity:.92,toneMapped:false}));m.geometry.translate(w/2,0,0);at(m,x,y,.1);m.renderOrder=4;o.add(m);return m};
 const one=bubble(1.9,.84,-1),two=bubble(1.7,.84,1);g.add(one,two);
 const lines=[bar(one,-.68,.13,1.36),bar(one,-.68,-.13,.9),bar(two,-.6,.13,1.2),bar(two,-.6,-.13,.62)];
 const h=solid(heart(.13),.02,glass(0xff2f62,.95),.06,8);h.renderOrder=5;at(h,.78,-.36,.2);one.add(h);
 return(t,a)=>{p.scale.setScalar(Math.max(.001,glide(t,.1,1.4)));p.rotation.y=Math.sin(a*.3)*.1;
  [[one,-.78,.78,.7],[two,.86,-.72,1.9]].forEach(([o,x,y,d],i)=>{const k=glide(t,d,1.2);o.scale.setScalar(Math.max(.001,k));o.position.set(x,y+Math.sin(a*.55+i*2)*.04,.35+(1-k)*1.2);o.rotation.y=(i?-1:1)*(.22+(1-k)*.8)});
  lines.forEach((m,i)=>m.scale.x=Math.max(.001,swell(t,(i<2?1.2:2.4)+(i%2)*.35,.7)));h.scale.setScalar(Math.max(.001,glide(t,3.9,.9)))}});

Promise.all(['600'].map(w=>document.fonts.load(w+' 60px "IBM Plex Sans"'))).then(()=>{redraw.forEach(d=>d());dirty=true}).catch(()=>{});

/* ---------- 35mm: the finished picture goes through one film shader ---------- */
const fxU={img:{value:null},t:{value:0},px:{value:new T.Vector2(1,1)},flare:{value:0},at:{value:new T.Vector2(.5,.5)}};
const fxCam=new T.OrthographicCamera(-1,1,1,-1,0,1),fxScene=new T.Scene();
fxScene.add(new T.Mesh(new T.PlaneGeometry(2,2),new T.ShaderMaterial({uniforms:fxU,depthTest:false,depthWrite:false,toneMapped:false,
vertexShader:'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}',
fragmentShader:`uniform sampler2D img;uniform float t,flare;uniform vec2 px,at;varying vec2 u;
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
vec3 hot(vec2 p,float l){vec3 c=textureLod(img,p,l).rgb;return c*smoothstep(.45,1.,max(c.r,max(c.g,c.b)));}
void main(){
 float f=floor(t*18.),asp=px.x/px.y;vec2 p=u+(vec2(h(vec2(floor(t*9.),1.)),h(vec2(floor(t*9.),2.)))-.5)*.5/px;   // the frame is never quite still
 vec2 m=p-.5;float r=dot(m,m);vec2 o=m*r*.007;                                                    // old glass splits colours at the edges
 vec3 c=vec3(texture2D(img,p+o).r,texture2D(img,p).g,texture2D(img,p-o).b);
 vec3 g=vec3(0.);for(int i=0;i<8;i++){float a=float(i)*.785+.3;vec2 d=vec2(cos(a)/asp,sin(a));g+=hot(p+d*.016,3.)+hot(p+d*.045,5.)*.8;}
 c+=g/16.*vec3(.62,.5,.85)*(1.-c*.8);                                                            // light spreads in the film
 vec2 d=(p-at)*vec2(asp,1.);c+=flare*(exp(-abs(d.y)*110.)*exp(-abs(d.x)*1.7)*.9+exp(-abs(d.y)*26.)*exp(-abs(d.x)*3.)*.2)*vec3(.62,.5,1.)*(1.-c*.7);
 float y=dot(c,vec3(.3,.59,.11));c=mix(vec3(y),c,1.06);
 c+=vec3(.004,.0,.016)*(1.-y);c*=1.-.62*smoothstep(.14,.6,r);
 c+=(h(floor(u*px/1.5)+vec2(mod(f,61.)*3.7,mod(f,53.)*5.1))-.5)*.075*(1.2-.75*y);                 // grain
 gl_FragColor=vec4(clamp(c,0.,1.),1.);}`})));
let shotTex=null;const zero=new T.Vector2(),mid=V();
function draw(){
 ren.render(scene,cam);
 const w=ren.domElement.width,h=ren.domElement.height;
 if(!shotTex||shotTex.image.width!==w||shotTex.image.height!==h){shotTex?.dispose();shotTex=new T.FramebufferTexture(w,h);shotTex.generateMipmaps=true;shotTex.minFilter=T.LinearMipmapLinearFilter;shotTex.magFilter=T.LinearFilter;fxU.img.value=shotTex;fxU.px.value.set(w,h)}
 ren.copyFramebufferToTexture(zero,shotTex);ren.render(fxScene,fxCam);
}

/* ---------- Layout: 8 units high; the strips leave the middle free ---------- */
let W=0,H=0,free=2,midY=0,topY=3,small=.8,room=1;
function size(){W=box.clientWidth;H=box.clientHeight;if(!W||!H)return;ren.setSize(W,H,false);const a=W/H,half=4*a;cam.aspect=a;
 cam.position.z=4/Math.tan(Math.PI/12);cam.updateProjectionMatrix();
 free=clamp(half*.53,1.75,3.1);const low=-4+8*CAP/H,phone=H<420;
 topY=phone?3.25:4-8*62/H;small=phone?1.15:clamp(8*150/H/2.22,.4,.8);
 const top=topY-(phone?.55:.4);midY=(top+low)/2+.05;room=Math.min((top-low)/4.15,free*2/4.05,1.3);
 for(const{m,s,i}of strips){const x=free+SW*.5+i*(SW+.13);m.position.set(s*x,0,-.5+i*.22);m.rotation.y=-s*.2;m.visible=x-SW<half+.4}
 dirty=true}
new ResizeObserver(()=>{size();if(REC||!still)draw()}).observe(box);

/* A little depth when the pointer moves over the sign-in page. */
const lean=new T.Vector2(),aim=new T.Vector2();
const seePointer=e=>{aim.set(clamp(e.clientX/parent.innerWidth*2-1,-1,1),clamp(1-e.clientY/parent.innerHeight*2,-1,1))};
if(!still&&!REC){parent.addEventListener('pointermove',seePointer);addEventListener('pagehide',()=>parent.removeEventListener('pointermove',seePointer))}

/* ---------- Frame ---------- */
const CUT=.55;                        // the old scene goes back into the light, then the new one comes out
let slow=0,last=performance.now(),time=0,seen=0,old=-1,cutAt=9,speed=still?0:1,up=0,atTop=0;
function step(dt){
 speed+=((playing?1:0)-speed)*(still?1:1-Math.exp(-dt*3));   // "pause" stops the film too
 const run=dt*speed;time+=run;
 if(playing){since+=run;if(since>HOLD)go(1)}
 const ease=k=>still?1:1-Math.exp(-dt*k),a=time;
 if(seen!==target){old=((seen%S)+S)%S;seen=target;cutAt=still?9:0;sets[idx()].t=still||!playing?HOLD*.8:0}
 cutAt+=dt;const now=idx(),z=sets[now];if(cutAt>CUT)z.t+=run;if(still)z.t=HOLD*.8;

 up+=(1-up)*ease(.9);                                        // the light comes on once
 atTop+=((now?1:0)-atTop)*ease(2.6);
 const flash=still?0:Math.exp(-(((cutAt-CUT)/.34)**2))*(cutAt<3?1:0),open=now===0&&!still?Math.exp(-((z.t-.55)**2)*5):0;
 const cy=midY;
 light.position.y=cy;lightU.t.value=a;lightU.power.value=up*(1+Math.sin(a*.7)*.04+flash*.35+open*.5);
 lightU.core.value=T.MathUtils.lerp(.0,.42,atTop)+flash*.42+open*.9;
 veil.position.y=cy;veil.scale.setScalar(6.5*room);veil.material.opacity=flash*.34;
 stripU.shine.value=up*(1+flash*.25);
 for(const{u,dir}of strips)u.roll.value+=run*.021*dir;
 rims.forEach(l=>l.position.y=cy+1.2);

 sets.forEach((q,i)=>{let k=0;if(i===now)k=cutAt>CUT?1:0;else if(i===old&&cutAt<CUT)k=1-T.MathUtils.smoothstep(cutAt,0,CUT);
  q.g.visible=k>0;if(!k)return;q.up(q.t,a);q.g.scale.setScalar(room*(.55+.45*k));q.g.position.set(0,cy,(k-1)*2.2)});

 /* The logo: letters far apart and close to the lens, drawn together as the light comes up. */
 const t0=now===0&&!still?sets[0].t:9,e=glide(t0,.15,3.2);
 letters.forEach(({l,x},i)=>{l.position.set(x*(1-e)*.75,0,(1-e)*(1.6+i*.12));l.rotation.y=(1-e)*(i-2.5)*-.22});
 const big=Math.min(free*2/2.22*.78,1.9);
 logo.visible=now!==0||t0>.02||atTop>.02;
 logo.scale.setScalar(T.MathUtils.lerp(big*(1+Math.min(t0,HOLD)*.006),small,atTop)*(now===0?.5+.5*T.MathUtils.smoothstep(t0,0,.5):1));
 logo.position.set(0,T.MathUtils.lerp(cy,topY,atTop),T.MathUtils.lerp(.4,0,atTop));
 logo.rotation.set(0,Math.sin(a*.4)*.09*(1-atTop*.6),0);
 sweep.position.set(-4+((a*.55)%4)*2.6,cy+.8,1.7);sweep.intensity=now===0?16:5;

 lean.lerp(aim,ease(2.5));cam.position.x=lean.x*.28+Math.sin(a*.18)*.1;cam.position.y=lean.y*.16;cam.lookAt(0,0,-.5);
 fxU.t.value=still?1:fxU.t.value+dt;mid.set(0,cy,-1).project(cam);fxU.at.value.set(mid.x*.5+.5,mid.y*.5+.5);fxU.flare.value=flash*.55+open*.9;
 draw();
}
function frame(now){
 requestAnimationFrame(frame);
 const gap=now-last;last=now;if(!W)return;
 /* A device that can't keep up draws fewer pixels. */
 if(gap>25&&gap<120)slow++;else if(slow>0)slow-=.5;if(slow>50&&ren.getPixelRatio()>1){slow=0;ren.setPixelRatio(Math.max(1,ren.getPixelRatio()*.75));size()}
 if(still&&!dirty)return;dirty=false;
 step(Math.min(.05,gap/1000));
}
size();
if(REC){window.promoStep=step;window.promoGo=n=>go(n-idx());window.promoReady=true}else{frame(performance.now());tell('ready')}
}
const pics={};
Promise.all(Object.entries(COVERS).map(([k,[,,src]])=>new Promise((ok,no)=>{const i=pics[k]=new Image();i.onload=ok;i.onerror=()=>no(new Error('cover '+k));i.src=src}))).then(()=>document.fonts.load('600 60px "IBM Plex Sans"').catch(()=>{})).then(start).catch(e=>{console.error(e);tell('failed')});
}
