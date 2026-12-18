// Original 2:1 world pixel assets for the midnight kitchen. Run with node and pngjs.
const { PNG } = require("pngjs");
const fs = require("fs");
const path = require("path");
const out = path.resolve(__dirname, "../GodotProject/Assets/Ember");
let img, seed=1238;
function start(w,h){ img=new PNG({width:w,height:h}); }
function save(name){ fs.writeFileSync(path.join(out,name+".png"), PNG.sync.write(img)); }
function rand(n){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return Math.floor(seed*n/4294967296)}
const ink='1b1523', deep='382034',gold='f6ac4c',sun='ffe597',cream='fff4d6',bronze='b76232',mahogany='702b2d',
 jade='428a85',jadeD='265263',jadeL='84dddd',silver='a1bac2',blue='56677e',purple='393347',red='c13a35',orange='f86832';
const colors={};
function rgba(c){return colors[c] ||= [0,2,4,6].map(k=>parseInt(c.slice(k,k+2)||'ff',16))}
function rect(x,y,w,h,c){
 const a=rgba(c),end=Math.min(img.width,x+w),bottom=Math.min(img.height,y+h);
 for(let j=Math.max(0,y);j<bottom;j++)for(let i=Math.max(0,x);i<end;i++){
  let k=(j*img.width+i)*4; for(let m=0;m<4;m++)img.data[k++]=a[m]
 }
}
function line(x,y,u,v,c){
 let n=Math.max(1,Math.abs(x-u),Math.abs(y-v))
 for(let i=0;i<=n;i++)rect(Math.round(x+(u-x)*i/n),Math.round(y+(v-y)*i/n),1,1,c)
}
function oval(x,y,w,h,c){
 for(let i=-h;i<=h;i++){let r=Math.round(w*Math.sqrt(1-i*i/((h+0.25)**2)));rect(x-r,y+i,r*2+1,1,c)}
}
function rim(x,y,w,h,c,d){
 rect(x+1,y,w-2,h,c);rect(x,y+1,w,h-2,c); rect(x+1,y+1,w-2,h-2,d)
}
function dot(x,y,c){rect(x,y,1,1,c)}
function gleam(x,y,c){rect(x-2,y,5,1,c);rect(x,y-2,1,5,c);dot(x,y,cream)}
for(let hot of [false,true]){
 start(146,27)
 for(let y=1;y<26;y++){
  let f=Math.abs(13-y), x=3+rand(5)+Math.round(f*.5)-Math.round(y*.25)
  let w=146-x-rand(6)-Math.round(y*.35)
  rect(x,y,w,1,hot?(y<3?'ffbd58':y>23?'6d1b25':y<12?'cf3822':'ac221e'):'230f1deb')
  if(hot){rect(x+3,y,rand(33),1,'e84a22');rect(x+w-4-rand(12),y,6,1,mahogany)}
 }
 for(let y of [1,25]){
  rect(16,y,114,1,hot?gold:'733532');rect(57,y,34,1,hot?sun:'a75a39')
 }
 for(let s of [-1,1]){
  let x=73+51*s
  for(let i=-3;i<=3;i++)rect(x-3+Math.abs(i),13+i,7-2*Math.abs(i),1,hot?sun:bronze)
  if(hot){dot(x,13,red);line(x-6*s,10,x-9*s,13,cream);line(x-6*s,16,x-9*s,13,cream)}
 }
 save(hot?"stroke_hot":"stroke")
}
// Tongue and groove floorboards. Muted contrast so drops and damage cues stand out.
start(512,384)
rect(0,0,512,384,'231c29')
for(let y=0;y<384;y+=24){
 let phase=rand(128)
 for(let i=-1;i<4;i++){
  let x=phase+i*128
  for(let u of [x,x+512,x-512]){
   if(u>=512||u+128<=0)continue
   rect(u+1,y+1,127,23,['4d3033','523437','473039','4c3037','4d3339'][rand(5)])
   rect(u+2,y+1,125,1,'71413a');rect(u+1,y+2,1,21,'59373b')
   rect(u+2,y+23,125,1,'37232c')
   for(let j=0;j<22;j++){
    let q=rand(106)+2
    rect(u+q,y+3+rand(19),Math.min(126-q,rand(38)+1),1,['523638','412835','5b3838','493036'][rand(4)])
   }
   for(let p of [u+4,u+123])for(let j of [5,19]){
    dot(p,y+j,'2e222e');dot(p,y+j+1,'774337')
   }
   if(!rand(3)){let a=u+22+rand(76);oval(a,y+12,11,3,'432735');oval(a,y+12,9,2,'59363a');oval(a,y+12,6,1,'392532')}
  }
 }
}
save('boards')
start(128,128)
for(let y=0;y<128;y++)for(let x=0;x<128;x++){
 let a=Math.pow(Math.max(0,1-Math.hypot(x-63.5,y-63.5)/64),2)
 dot(x,y,'fffaff'+Math.round(a*255).toString(16).padStart(2,'0'))
}
save('glow')
start(64,44)
rect(0,0,64,44,ink)
rect(0,2,64,34,'492230')
for(let i=0;i<64;i+=8){
 rect(i+1,4,6,21,'70242b');rect(i+2,4,1,20,'9d3931')
 rect(i+4,6,2,16,'4f202b')
 rect(i,27,7,4,'a75331');rect(i+1,27,3,2,'e5963a')
}
for(let [y,c] of [[1,bronze],[2,gold],[4,deep],[23,'aa5226'],[25,ink],[31,ink],[33,bronze],[35,gold],[36,mahogany],[39,'382733']]) rect(0,y,64,1,c)
save('wall')
start(104,52)
rect(0,0,104,46,'261829')
for(let j=0;j<6;j++){
 rect(0,j*8,104,6,'713239');rect(0,j*8,104,2,'a24c39')
 rect(0,j*8+5,104,1,'4e2735')
}
for(let x of [0,98]){rect(x,0,6,48,bronze);rect(x+1,0,2,48,gold)}
for(let u of [30,52,74]){
 for(let i=-7;i<=7;i++){
  rect(u+i,22-Math.abs(i),1,5,gold);rect(u+i,20-Math.abs(i),1,2,sun)
 }
}
save('gate')
start(36,52)
rect(17,0,2,47,deep)
for(let j=-1;j<=1;j++)rect(16+j*3,37,3,10+rand(5),j?red:orange)
rim(12,34,12,6,ink,bronze);rect(13,36,10,2,gold)
oval(18,21,15,14,ink);oval(18,21,14,13,'8d222e')
oval(18,20,12,12,red);oval(18,19,10,11,'f15225')
oval(18,19,6,11,'ff9327');oval(18,20,4,9,sun)
for(let j of [10,14,26,30])rect(9,j,18,1,'cd4721')
rim(11,4,14,6,ink,bronze);rect(12,6,12,2,gold);rect(13,6,4,1,sun)
rect(13,34,10,1,orange);rect(9,16,1,7,sun);gleam(14,17,sun)
save('lantern')

// Hand-drawn sprites, one texel per two logical units. Worktops are centered at local y=-8.
function counter(w,base,trim){
 start(w,42)
 rim(2,15,w-4,26,ink,deep)
 rect(3,40,5,2,ink);rect(w-8,40,5,2,ink)
 rect(3,22,w-6,16,base)
 rect(5,32,w-10,6,deep)
 rect(4,37,w-8,2,bronze);rect(6,37,w-12,1,gold)
 rect(4,28,w-8,1,ink)
 for(let x of [4,w-6]){rect(x,28,2,9,bronze);rect(x,28,1,7,gold)}
 for(let x=7;x<w-8;x+=5)rect(x,30,3,6,base)
 rim(1,6,w-2,23,ink,trim)
 rect(2,7,w-4,1,sun)
 rect(2,26,w-4,2,bronze);rect(3,26,w-6,1,gold)
 rect(3,8,w-6,17,base)
}
function crock(x,y,c){
 oval(x,y+3,3,4,deep);rect(x-2,y,5,6,c);rect(x-1,y,1,5,gold)
 rim(x-3,y-2,7,4,ink,bronze);rect(x-1,y-2,3,1,sun)
}
counter(40,mahogany,bronze)
rim(3,9,34,17,deep,'a44f2d')
rect(4,10,32,14,'e39950');rect(4,10,32,1,sun)
for(let j=0;j<16;j++)rect(5+rand(24),12+rand(11),1+rand(6),1,rand(2)?'d58543':'efb667')
for(let j=0;j<10;j++){rect(22+j,18-j,6,1,ink);rect(23+j,18-j,4,1,j>6?bronze:silver);dot(23+j,18-j,cream)}
rect(23,19,5,1,ink);line(25,17,31,11,cream)
rect(12,31,16,3,ink);rect(13,31,14,2,bronze);rect(13,31,12,1,sun)
save("board")
counter(60,'613145',gold)
for(let x of [15,45]){
 oval(x,19,12,7,deep);oval(x,17,12,7,ink)
 oval(x,17,11,7,blue);oval(x,17,10,6,'7eb2be')
 oval(x,15,12,6,ink);oval(x,15,11,5,cream)
 oval(x,15,9,4,jadeD);oval(x,16,8,3,jade);rect(x-5,17,7,1,jadeL)
 rect(x-4,22,7,1,cream);rect(x-4,32,8,2,gold)
}
crock(25,4,red);crock(33,5,jade)
rect(29,29,2,8,ink)
save("brine")
counter(40,purple,blue)
rect(2,7,36,1,silver);rect(3,8,34,17,blue)
oval(20,17,15,9,ink);oval(20,17,13,8,'302b3a');oval(20,17,11,6,blue)
oval(20,17,9,5,ink)
for(let x of [7,28])for(let y of [10,19]){rim(x,y,6,6,ink,purple);rect(x+1,y+1,4,1,silver)}
for(let x of [9,27]){
 oval(x,33,3,3,ink);oval(x,33,2,2,red);rect(x,31,1,2,sun)
}
rect(15,30,7,5,ink);rect(16,32,5,1,bronze)
save("stove")
counter(32,jadeD,silver)
rect(3,9,26,16,cream);rim(4,10,24,14,blue,ink)
rect(6,12,20,11,'225878');rect(6,14,20,8,'2d92a1');rect(7,16,18,6,'58cccd')
rect(7,14,5,1,cream);rect(15,18,6,1,'c3ffdd');rect(22,16,4,1,cream)
rim(5,1,14,5,ink,silver);rect(6,2,11,1,cream)
rim(5,2,5,10,ink,blue);rect(6,2,2,9,silver);rect(6,3,1,6,cream)
rim(15,2,5,8,ink,blue);rect(16,2,2,5,cream);rect(15,7,5,2,silver)
rim(22,5,5,5,ink,red);rect(5,26,22,2,silver);rect(9,29,12,10,ink)
for(let y=29;y<38;y++)rect(10,y,10,1,y%4?jadeL:cream)
gleam(21,19,cream)
save("sink")
counter(34,'53313b',bronze)
for(let x of [5,26]){
 rect(x,3,4,22,ink);rect(x+1,4,2,20,bronze);rect(x+1,4,1,2,sun)
}
for(let y=31;y<36;y+=2)rect(9,y,16,1,bronze)
save("china")
start(26,15)
oval(13,9,11,5,ink);oval(13,8,11,5,blue);oval(13,8,10,5,silver)
oval(13,6,12,5,ink);oval(13,6,11,4,cream);oval(13,6,8,3,'37649a');oval(13,6,6,2,'fbf1d7')
rect(7,10,8,1,cream);rect(14,11,4,1,jadeD)
save('plate')
counter(40,mahogany,bronze)
for(let y=9;y<25;y+=4){rect(3,y,34,3,bronze);rect(3,y,34,1,gold)}
for(let x of [4,33]){
 rect(x,2,3,25,deep);rect(x,2,1,22,bronze);dot(x,2,sun)
}
rect(4,4,31,3,deep);rect(4,4,31,1,gold)
save('rack')
start(36,50)
rim(2,4,32,45,ink,mahogany)
rect(3,6,30,2,bronze);rect(4,9,28,14,deep)
for(let x of [6,12,21,27]){
 let c=x<18?(x===6?jade:'7daf48'):(x===21?orange:red)
 oval(x,17,3,4,ink);oval(x,16,2,3,c);rect(x-1,14,1,2,sun);rect(x,12,2,2,jade)
}
rect(4,19,28,3,bronze);rect(4,19,28,1,gold)
for(let x of [4,18]){
 rim(x,23,14,22,deep,bronze);rect(x+2,25,10,18,'99342b')
 rect(x+3,26,8,14,'762731')
 for(let j=0;j<3;j++)rect(x+4+j*3,26,1,15,'b3442c')
 let l=x===4?15:20
 rect(l-1,31,3,7,ink);rect(l-1,31,2,6,gold);dot(l-1,31,sun)
}
rim(0,0,36,9,ink,bronze);rect(1,2,34,2,gold);rect(3,2,18,1,sun)
for(let x=2;x<32;x+=6){rect(x,5,3,4,deep);rect(x,5,2,3,red)}
rect(3,45,30,1,gold);rim(14,5,8,6,ink,bronze);gleam(18,8,gold)
save('cabinet')
start(34,38)
rim(3,8,28,29,ink,jadeD)
rect(5,12,21,20,jade);rect(7,14,2,18,jadeL);rect(4,33,26,2,blue)
for(let x of [12,16,20,24])rect(x,18,2,13,jadeD)
rim(12,0,10,6,ink,blue);rim(1,4,32,12,ink,jadeD);rect(2,5,30,6,jade)
rect(3,5,22,1,jadeL);rect(2,11,30,2,silver);rect(4,11,12,1,cream)
rim(12,18,10,10,ink,'d09545');rect(14,20,6,1,ink);rect(15,22,4,4,ink)
save('bin')
for(let pot of ['wok','pan','pot']){
 start(40,32)
 let deepPot=pot==='pot',wok=pot==='wok',x=18,y=deepPot?10:15,r=deepPot?12:14
 if(deepPot){
  rim(1,10,35,7,ink,bronze);rim(6,10,25,17,ink,red)
  oval(x,24,11,5,ink);oval(x,23,10,5,red);rect(7,13,22,11,red)
  rect(9,14,3,11,orange);rect(10,15,1,8,sun);rect(23,14,4,12,'7d2631')
  rect(9,26,16,1,bronze)
 }else{
  rim(0,12,11,6,ink,bronze)
  for(let i=0;i<13;i++){rect(27+i,12-Math.floor(i*.65),1,6,ink);rect(27+i,13-Math.floor(i*.65),1,3,bronze);dot(27+i,13-Math.floor(i*.65),gold)}
  oval(x,y+(wok?5:3),r,8,ink);oval(x,y+(wok?5:3),r-1,7,wok?purple:bronze)
  rect(x-8,y+9,9,1,wok?blue:gold)
 }
 oval(x,y,r+1,9,ink);oval(x,y,r,8,wok?silver:gold)
 oval(x,y,r-1,7,ink);oval(x,y,r-2,6,wok?'393949':'554350')
 oval(x+1,y-1,r-4,5,wok?'242437':'413447')
 rect(x-8,y-6,5,1,cream);rect(x-5,y-7,7,1,cream)
 if(!wok&&!deepPot)oval(x,y,5,3,'6d4b47')
 save(pot)
}
