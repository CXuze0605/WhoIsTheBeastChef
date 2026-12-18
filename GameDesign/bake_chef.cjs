// Bake complete, independent native-pixel animation cels. Run with Node + pngjs.
// The engine only plays finished sprites. No joints, shader masking or arm overlays.
// Source art belongs to the project. Coordinates are relative to the chef's feet.
const fs = require('fs'), path = require('path'), { PNG } = require('pngjs');
const base = path.join(__dirname,'../GodotProject/Assets');
const out = path.join(base,'Ember');
const load = p => PNG.sync.read(fs.readFileSync(p));
const blank = (width,height) => new PNG({width,height});
const save = (name,p) => fs.writeFileSync(path.join(out,name+'.png'),PNG.sync.write(p));
const source = load(path.join(__dirname,'steak_pair.png'));
const dirs = ['south','south-east','east','north-east','north','north-west','west','south-west'];
const pose = (mode,dir,i) => load(path.join(base,'Characters/Player/ChefWuxia01/animations',mode,dir,'frame_00'+i+'.png'));
const {sin,cos,round,abs,min,max,hypot,PI} = Math;
const tau = 2*PI;
const mix = (a,b,t) => a.map((v,i)=>v*(1-t)+b[i]*t);
const plus = (a,b) => [a[0]+b[0],a[1]+b[1]];
const minus = (a,b) => [a[0]-b[0],a[1]-b[1]];
const mul = (a,k) => [a[0]*k,a[1]*k];
const len = v => hypot(...v);
const unit = v => mul(v,1/max(len(v),.001));
const normal = v => [-v[1],v[0]];
const rot = (v,a) => [v[0]*cos(a)-v[1]*sin(a),v[0]*sin(a)+v[1]*cos(a)];
const pack = c => typeof c==='number'?c:parseInt(c+'ff',16);
function sample(p,x,y) {
  x=round(x);y=round(y);
  if(x<0||x>=p.width||y<0||y>=p.height)return 0;
  return p.data.readUInt32BE((x+y*p.width)*4);
}
function stamp(p,x,y,c) {
  x=round(x);y=round(y);
  if(x>=0&&x<p.width&&y>=0&&y<p.height)p.data.writeUInt32BE(pack(c),(x+y*p.width)*4);
}
// Import each cell of the paired weapon sheet onto the project's 64 x 96 canvas.
// A single, common pivot allows both grades to share exactly the same choreography.
function steak(k) {
  const icon=blank(64,96);
  for(let y=0;y<96;y++)for(let x=0;x<64;x++){
    const rgba=[0,0,0];let m=0;
    for(let a=0;a<6;a++)for(let b=0;b<6;b++){
      const col=sample(source,724*k+358+(x-32+(a+.5)/6)*11.3,(y+(b+.5)/6)*11.3125);
      if((col&255)<128)continue;
      rgba[0]+=col>>>24;rgba[1]+=(col>>>16)&255;rgba[2]+=(col>>>8)&255;m++;
    }
    if(m>=18)stamp(icon,x,y,rgba.reduce((s,v)=>s*256+round(v/m),0)*256+255);
  }
  if(k) {
    for(let y=3;y<91;y++)for(let x=1;x<63;x++){
      const c=sample(icon,x,y);
      if((c&255)===0)continue;
      const onEdge=[[-2,0],[2,0],[0,-2],[0,2]].some(([a,b])=>!(sample(icon,x+a,y+b)&255));
      if(onEdge&&y<49)stamp(icon,x,y,x+y<47?'ffdc62':'f79c2d');
      if(y>48&&y<63&&abs(x-31)<2)stamp(icon,x,y,'ffd066');
    }
    // Gilded insets remain readable when the quickbar scales the item to 40px.
    for(let [cx,cy] of [[20,23],[42,32],[31,12]])for(let y=-3;y<=3;y++)for(let x=-2;x<=2;x++)
      if(abs(x)+.65*abs(y)<2.1)stamp(icon,cx+x,cy+y,abs(x)+abs(y)<2?'fff3a9':'ffb62b');
  }
  save(k?'steak_gilt':'steak',icon);
  return icon;
}
const icons=[steak(0),steak(1)];
const ink='110e19',line='36212a',black='211d2f',slate='444555',
  tan='a38b70',cream='efdfc5',ivory='fff0d7',shade='c7ad8e',brown='6e493f',
  red='a12035',blush='ef5250',wine='5f182e',gold='ffad37',sun='ffea92',
  skin='f5ab74',skinHi='ffce91',rust='c46043',steel='7793a7',ice='c2e5ed';
const CELL=136,HEIGHT=148,foot=[68,92];
let page,ox,oy;
function dot(x,y,c) {
  x=round(x)+foot[0];y=round(y)+foot[1];
  if(x<=0||x>=CELL-1||y<=0||y>=HEIGHT-1)throw Error('Cropped sprite: '+x+','+y);
  stamp(page,ox+x,oy+y,c);
}
function box(x,y,w,h,c){for(let j=0;j<h;j++)for(let i=0;i<w;i++)dot(x+i,y+j,c)}
function disk(p,r,c,ry=r) {
  const [x,y]=p.map(round);
  for(let j=-Math.floor(ry);j<=ry;j++)for(let i=-Math.floor(r);i<=r;i++)
    if(i*i/(r*r)+j*j/(ry*ry)<=1)dot(x+i,y+j,c);
}
function stroke(a,b,c,r=0){
  const n=max(1,Math.ceil(max(abs(a[0]-b[0]),abs(a[1]-b[1]))));
  for(let i=0;i<=n;i++){
    const p=mix(a,b,i/n);
    if(r)disk(p,r,c);else dot(...p,c);
  }
}
function poly(vertices,c){
  const v=vertices.map(p=>p.map(round)),ys=v.map(p=>p[1]);
  for(let y=min(...ys);y<=max(...ys);y++){
    const xs=[];
    v.forEach(([x1,y1],i)=>{
      const [x2,y2]=v[(i+1)%v.length];
      if((y1<=y&&y<y2)||(y2<=y&&y<y1))xs.push(x1+(x2-x1)*(y-y1)/(y2-y1));
    });
    xs.sort((a,b)=>a-b);
    for(let k=1;k<xs.length;k+=2)for(let x=round(xs[k-1]);x<=round(xs[k]);x++)dot(x,y,c);
  }
  v.forEach((p,i)=>stroke(p,v[(i+1)%v.length],c));
}
function panel(v,c,o=ink){poly(v,c);v.forEach((p,i)=>stroke(p,v[(i+1)%v.length],o))}
// Inked cuff, thumb wrapped over the tool, knuckles catching the overhead light.
function hand(p,flip) {
  let [x,y]=p.map(round);
  box(x-2,y-3,5,7,ink);box(x-3,y-2,7,5,ink);
  box(x-2,y-2,5,5,rust);box(x-2,y-2,5,3,skin);
  box(x-1,y-2,3,1,skinHi);
  dot(x+flip,y+1,brown);dot(x+2*flip,y,skinHi);
  dot(x-2*flip,y+1,skin);dot(x-flip,y+2,skin);
}
function sleeve(root,wrist,s,depth,raised=0){
  const elbow=plus(mix(root,wrist,.5),[-s*(1+depth),3+depth-raised]);
  const cuff=mix(elbow,wrist,.03);
  stroke(root,cuff,ink,4.55);stroke(elbow,wrist,ink,3.15);
  stroke(root,cuff,tan,3.55);
  stroke(plus(root,[0,-1]),plus(cuff,[0,-1]),cream,2.5);
  disk(plus(root,[0,-1]),2.55,ivory);
  stroke(cuff,wrist,rust,2.1);stroke(plus(cuff,[0,-1]),plus(wrist,[0,-1]),skin,1.3);
  const n=normal(unit(minus(wrist,root)));
  const edge=plus(cuff,mul(unit(minus(wrist,root)),1));
  stroke(plus(edge,mul(n,-3)),plus(edge,mul(n,3)),line,1.1);
  stroke(plus(cuff,mul(n,-3)),plus(cuff,mul(n,3)),shade,1.05);
  stroke(plus(cuff,mul(n,-2)),plus(cuff,n),ivory);
}
function torso(hip,neck,f,s) {
  const [x,y]=hip, [a,b]=neck, w=abs(f)<.15?5:7;
  panel([[a-w,b+2],[a-4,b-1],[a+4,b-1],[a+w,b+2],[x+w,y],[x-w,y]],cream);
  poly([[a-w+1,b+2],[a-w+3,b+2],[x-w+3,y-3],[x+w-1,y-3],[x+w-1,y-1],[x-w+1,y-1]],shade);
  stroke([x-w+1,y-1],[x+w-1,y-1],tan);
  stroke([a-3,b+1],[a+2,b+1],ivory,1);
  if(f>-.3){
    let k=s*(1-abs(f))*4;
    stroke([a-3+k,b],[a+k,b+4],brown);
    stroke([a+3+k,b],[a+k,b+4],line);
    stroke([a+k,b+4],[x+k,y-2],brown);
    for(let j of [6,9])box(a+k-s*2,b+j,2,1,line);
  }else stroke([a-3,b],[a+3,b],tan);
  panel([[x-w-1,y-1],[x+w+1,y-1],[x+w,y+5],[x+2,y+7],[x-w,y+5]],f<-.3?shade:wine);
  stroke([x-w,y],[x+w,y],black);
  stroke([x-w+1,y+1],[x+w-1,y+1],f<-.3?cream:red);
  if(f>-.3){
    stroke([x-3,y+2],[x+3,y+2],brown);
    box(x+s*(w-2),y+1,3,6,line);box(x+s*(w-2)+1,y+1,1,5,ivory);
    dot(x,y+1,gold);
  }
}
function head(p,face,dir,wind){
  const [x,y]=p.map(round);
  // Native breathing cels preserve the exact face and headband at its 1px scale.
  for(let j=25;j<=46;j++)for(let i=32;i<78;i++){
    if(j>=45 && (dir===0||dir===4) && abs(i-54)>7)continue;
    const c=sample(face,i,j);
    if((c&255)<128)continue;
    const tail=abs(i-54)>10 && j<46;
    dot(x+i-54,y+j-46+(tail?round(wind*min(1,(abs(i-54)-10)/4)):0),c);
  }
}
function legs(src,dir,spread,s){
  for(let j=65;j<=89;j++)for(let i=32;i<76;i++){
    const c=sample(src,i,j);
    if((c&255)<128)continue;
    const tx=i-54;
    if(j<69&&abs(tx)>8&&((c>>>24)>130 || abs(tx)>11))continue;
    const offset=round((j-65)/15*spread);
    dot(tx+(dir===2||dir===6?s:Math.sign(tx))*offset,j-78,c);
  }
}
function cleaver(h,tip){
  const a=unit(minus(tip,h));
  let n=normal(a);
  if(n[1]<0)n=mul(n,-1);
  const v=(x,y)=>plus(plus(tip,mul(a,x)),mul(n,y));
  stroke(plus(h,mul(a,-4)),tip,ink,2);stroke(plus(h,mul(a,-4)),tip,'914221',1);
  stroke(h,v(-5,0),gold);
  panel([v(-6,-3),v(7,-3),v(7,3),v(5,5),v(-6,5)],steel);
  poly([v(-5,-2),v(6,-2),v(6,2),v(-5,3)],ice);
  stroke(v(-5,4),v(5,4),'fffbe4');stroke(v(-2,1),v(1,-2),ivory);
  dot(...v(4,-1),line);
}
function ladle(h,t,wash,press){
  const a=unit(minus(t,h)),n=normal(a);
  stroke(plus(h,mul(a,-4)),t,ink,1.9);
  stroke(plus(h,mul(a,-4)),t,'bb5f2c',1);
  stroke(plus(h,[0,-1]),plus(mix(h,t,.7),[0,-1]),'ffbc67');
  stroke(mix(h,t,.65),t,steel,1);
  stroke(mix(h,t,.68),t,ice);
  if(wash||press){
    stroke(plus(t,mul(n,-4)),plus(t,mul(n,4)),ink,2.5);
    stroke(plus(t,mul(n,-4)),plus(t,mul(n,4)),wash?sun:ice,1.45);
  }else{
    disk(t,4.35,ink,3.5);disk(t,3.3,ice,2.5);disk(t,2.3,steel,1.45);
    box(t[0]-2,t[1]-2,3,1,ivory);
  }
}

function weapon(hand,angle,grade,s){
  const tex=icons[grade], dir=[cos(angle),sin(angle)], side=mul(normal(dir),s);
  // 64x96 → 25x37 on the character grid. Sample in local bone coordinates.
  for(let y=-38;y<=38;y++)for(let x=-38;x<=38;x++){
    const u=(x*side[0]+y*side[1])*2.62+31.5;
    const v=70-(x*dir[0]+y*dir[1])*2.62;
    const c=sample(tex,u,v);
    if((c&255)>128){
      const edge=[[-2,0],[2,0],[0,2],[0,-2]].some(([du,dv])=>(sample(tex,u+du,v+dv)&255)<128);
      dot(hand[0]+x,hand[1]+y,edge&&v<46?(grade?gold:line):c);
    }
  }
}
// Each pose: lean, dip, upper arm reach, wrist height, blade angle from local east.
// The lower body leads the weight transfer. Follow-through settles back into guard.
const slash=[
 [0,0,12,-28,-54],[-1,-1,12,-32,-68],[-2,-2,11,-35,-80],
 [-1,-1,11,-34,-68],[4,1,17,-30,-36],[7,3,21,-23,-9],
 [8,4,21,-18,14],[7,5,19,-13,33],[6,5,17,-12,42],
 [5,4,15,-13,40],[4,3,14,-15,32],[3,2,13,-17,19],
 [2,2,12,-20,2],[2,1,11,-22,-16],[1,0,11,-25,-35],[0,0,10,-27,-51]
];
const chop=[.12,.35,.68,.91,1,.94,.69,.29,0,.01,.06,.10];
const fry=[0,.03,.09,.18,.34,.62,.91,1,.81,.52,.2,.04,0,0,0,0];
const idle=dirs.map(d=>[0,1,2,3].map(i=>pose('Breathing_Idle',d,i)));
const gaits=['Walking','Running'].map(mode=>dirs.map(d=>[0,1,2,3].map(i=>pose(mode,d,i))));
function paint(d,i,kind,range=0,grade=0,gait=-1,ready=1){
  const f=cos(d*PI/4),r=sin(d*PI/4),s=r<-.1?-1:1,u=[r,f],v=normal(u);
  const axe=kind==='slash'||kind==='guard',ch=kind==='chop',mixing=kind==='mix',st=kind==='stir'||mixing;
  const side=abs(r)>.93,back=f<-.3,ax=kind==='slash';
  let weight,dip,h,tip,angle=0,lift=0,bob=0,wind=0,faceIndex=0;
  let legFrame=idle[d][0];
  if(axe){
    let [lean,dy,reach,y,a]=slash[ax?i:0];
    if(gait>=0){
      const step=ax?Math.floor(i/4)%4:i;
      legFrame=gaits[gait][d][step];
      bob=[0,-2,0,-2][step];dy+=bob;
      if(!ax){a+=bob*3;y+=bob;}
      lean+=gait===1?3:1;
    }else if(!ax){
      dy=[0,-1,-1,0][i];y+=dy;a+=dy*3;faceIndex=i;
    }
    weight=lean;dip=dy;
    h=[r*reach+s*abs(f)*(back?13:9),y+f*5];
    angle=(r<-.1 ? PI-a*PI/180 : a*PI/180)+Math.asin(f)*s*(back?.58:.93);
    if(side&&ax&&i<=3)h[0]+=s*2;
    if(side&&!ax&&gait===1)h[0]+=s*3;
    if(back&&abs(r)<.3){
      angle=-PI/2 + (a+55)*PI/180; h[0]=13+lean*.5;
    }
    wind=round((2-lean)*.36);
  }else{
    const phase=i*tau/(st?16:12);
    lift=ch?chop[i]:st?fry[i]:.5-.5*cos(phase);
    weight=ch?(4-2*lift):(3+1.3*cos(phase)-1.6*lift);
    dip=ch?2-3*lift:round(1+1.25*sin(phase)-1.3*lift);
    wind=ch?round(2*lift-1):round(2*sin(phase-.6));
    // Match ProcessingStation work offsets. One native pixel = two world units.
    // The pickup and utility sheets use the same contact point as the work loop.
    const fixed=ready<1 || kind==='wash' || kind==='press';
    const radius=fixed?[(ch||kind==='wash')?25:29,35,29,35,35,35,29,35][d]:[25,29,32,35,39][range];
    const focus=plus(mul(u,radius),[0,ch?-13:-14]);
    tip=plus(focus,ch?[-s*lift*4,-lift*16]:plus(mul(v,5*sin(phase)),[3*cos(phase),-10*lift]));
    // Scrub against the stack below the tap. The press stays over the pan.
    if(kind==='wash'||kind==='press'){
      const scrub=kind==='wash';
      tip=plus(mul(u,radius),[3*sin(phase),scrub?-6+2*cos(phase):-12-4*lift]);
    }
    if(mixing){
      // The two bowls are 60 units apart. Work in the bowl nearest the leading hand.
      const feet=[[0,-49],[-49,-49],[-78,3],[-49,50],[-4,68],[49,50],[78,3],[49,-49]][d];
      const bowl=r>.1?-30:30;
      tip=[(bowl-feet[0])/2+4*cos(phase),(-14-feet[1])/2+2.5*sin(phase)];
    }
    // Rest the wrist short of the working edge. Keep elbows bent on the upstroke.
    const anchor=[s*(side?1:8),-24+dip];
    const reach=minus(tip,anchor);
    const travel=min(max(len(reach)-10,4),ch?22:19);
    h=plus(anchor,mul(unit(reach),travel));
    h[1]-=ch?3+3*lift:3+2*sin(phase);
    if(abs(r)<.2){
      h[0]+=5;
      if(back){
        // Stand slightly to the left. Raise the blade outside the head silhouette.
        h[0]+=5;
        if(!mixing)tip[0]+=13.5+(ch?6*lift:0);
      }
    }
    if(ch&&abs(r)<.2&&!back){
      h[0]-=3;
      h[1]+=3;
    }
    if(ready<1){
      weight*=ready;dip*=ready;wind=round(ready*wind);
      h=mix([s*(side?0:10),-13],h,ready);
      tip=mix([s*13,-12],tip,ready);
    }
  }
  const hip=[round(r*weight*.33),-17+round(dip*.4)];
  const neck=[round(r*weight),-32+round(dip)];
  const shoulder=[neck[0]+s*(side?-1:7),neck[1]+5];
  const headPos=plus(neck,[round(r*weight*.24),round(weight*.15)]);
  const other=[neck[0]+(side?2:-s*7),neck[1]+6];
  const brace=axe?plus(h,[-s*4,1]):mix([-s*7,-14],[neck[0]+s*(side?11:-5),-20+dip+f*3],ready);
  // Back hand tucks behind the belly in profile, visible on front and back views.
  const upper=()=>{torso(hip,neck,f,s);head(headPos,idle[d][faceIndex],d,wind)};
  const tool=()=>{
    if(ready<.48)return;
    if(axe)weapon(h,angle,grade,s);
    else if(ch)cleaver(h,tip);
    else ladle(h,tip,kind==='wash',kind==='press');
  };
  const leading=()=>{sleeve(shoulder,h,s,0,lift*2);tool();hand(h,s)};
  const support=()=>{sleeve(other,brace,-s,0);hand(brace,-s)};
  legs(legFrame,d,gait>=0?0:axe?1:0,s);
  if(back){
    support();leading();upper();
    // Back views show the near shoulder and its cuff up to the point of occlusion.
    disk(shoulder,4.2,line);disk(shoulder,3.4,cream);disk(plus(shoulder,[0,-1]),2.2,ivory);
  }else{
    if(side||f<.9)support();
    upper();
    if(!side&&f>.9)support();
    leading();
  }
}
function bake(name,cols,groups,render){
  page=blank(CELL*cols,HEIGHT*groups*8);
  for(let g=0;g<groups;g++)for(let d=0;d<8;d++)for(let i=0;i<cols;i++){
    ox=i*CELL;oy=(g*8+d)*HEIGHT;render(d,i,g);
  }
  save('chef_'+name,page);
}
bake('ready',6,2,(d,i,g)=>paint(d,0,g===0?'chop':'stir',1,0,-1,[0.04,.19,.41,.64,.82,.94][i]));
for(const kind of ['wash','press'])bake(kind,12,1,(d,i)=>paint(d,i,kind,1));
for(const kind of ['chop','stir']){
  for(let half=0;half<2;half++){
    const extraMix=kind==='stir'&&half===1;
    bake(kind+half,kind==='chop'?12:16,half===0||extraMix?3:2,(d,i,g)=>
      paint(d,i,extraMix&&g===2?'mix':kind,extraMix&&g===2?0:g+half*3));
  }
}
for(let grade=0;grade<2;grade++){
  bake('guard'+grade,4,3,(d,i,g)=>paint(d,i,'guard',0,grade,g-1));
  bake('slash'+grade,16,3,(d,i,g)=>paint(d,i,'slash',0,grade,g-1));
}
