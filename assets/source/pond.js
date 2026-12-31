// Pond Scum • deterministic, center-registered vector rigs.
// Clock inputs are seconds. Shapes live in local pixels with +X forward.
(function (host) {
'use strict';
const {cos,sin,PI,abs,max,min,pow} = Math, TAU=PI*2;
const fps=60, period=1.6;
const clip=(duration=period,loop=true)=>({duration,loop,frames:Math.round(fps*duration)});
const once=s=>clip(s,false);
const roster=[];
function define(id,label,group,w,h,scale,tint,clips){
  roster.push({id,label,group,w,h,scale,tint,clips});
}
for (const [id,name] of [['amoeba','Amoeba'],['harpoon','Harpoon'],['stomach','Stomach'],['colony','Colony']]) {
  define(id,name,'Cell',256,256,1,'#52f0c5',
    {rest:clip(),swim:clip(),burst:once(.18),gulp:once(.40),hurt:once(.30)});
}
define('rod','Rod swarm','Pond',128,128,.74,'#d4ef62',{swim:clip(.8)});
define('hook','Hook virus','Pond',144,144,.72,'#ff877a',{drift:clip(),latch:once(.5)});
define('lancer','Lancer','Pond',160,128,.90,'#ffd372',{swim:clip(),charge:once(.8)});
define('thorn','Thorn wheel','Pond',144,144,.78,'#ff8573',{spin:clip(),fold:once(2.4)});
define('whisker','Whisker','Pond',144,144,.74,'#88ddfe',{forage:clip(),pull:once(.6)});
define('ink','Ink sac','Pond',144,144,.73,'#c7a0ff',{drift:clip(),swell:once(.6)});
define('shield','Shieldback','Pond',160,144,.98,'#ffc762',{swim:clip(),block:once(.5)});
define('buds','Bud pair','Pond',176,144,.84,'#ff9781',{swim:clip(),divide:once(.8)});
define('bellmouth','Bellmouth','Predator',384,256,1.7,'#ff8b70',{feed:clip(),windup:once(1.5)});
define('wheel','Feeding wheel','Predator',160,160,1.7,'#ffb35f',{spin:clip(),windup:once(1.5)});
define('biomass','Biomass','Pond life',64,64,.53,'#ffdf86',{float:clip()});
define('dart','Dart','Pond life',96,64,.65,'#acffdd',{fly:clip(.4)});
define('moss','Moss frond','Pond life',256,128,1.28,'#74e4ae',{sway:clip(3.2)});
const byId=Object.fromEntries(roster.map(m=>[m.id,m]));
const dark='#061e2c', line='#052e3a', frost='#eaffef', mint='#abffde', gold='#ffcf67';
const polar=(r,a)=>[r*cos(a),r*sin(a)];
const clamp=v=>max(0,min(1,v));
const smooth=v=>{v=clamp(v);return v*v*(3-2*v)};
const bump=(u,peak=.4,end=1,start=0)=>smooth((u-start)/(peak-start))*smooth((end-u)/(end-peak));
const wrap=v=>v-Math.floor(v);
function brushes(c){
  function finish(f,s,w){
    if(f){c.fillStyle=f;c.fill()}
    if(s){c.strokeStyle=s;c.lineWidth=w;c.stroke()}
  }
  function stops(g,colors){
    colors.forEach((v,i)=>g.addColorStop(i/(colors.length-1),v));return g;
  }
  function grad(x,y,r,...colors){return stops(c.createRadialGradient(x,y,0,x,y,r),colors)}
  function band(x,y,X,Y,...colors){return stops(c.createLinearGradient(x,y,X,Y),colors)}
  function at(x,y,rot,fn,sx=1,sy=sx){
    c.save();c.translate(x,y);c.rotate(rot);c.scale(sx,sy);fn();c.restore();
  }
  function dot(x,y,r,f,s,w=1){
    c.beginPath();c.arc(x,y,r,0,TAU);finish(f,s,w);
  }
  function egg(x,y,rx,ry,f,s,w=1){
    c.beginPath();c.ellipse(x,y,rx,ry,0,0,TAU);finish(f,s,w);
  }
  function arc(x,y,r,a,b,color,w=1){
    c.beginPath();c.arc(x,y,r,a,b);finish(null,color,w);
  }
  function path(pts,f,s,w=1){
    c.beginPath();c.moveTo(...pts[0]);
    for(let i=1;i<pts.length;i++){
      let v=pts[i];
      if(v.length===2)c.lineTo(...v);
      else if(v.length===4)c.quadraticCurveTo(...v);
      else c.bezierCurveTo(...v);
    }
    if(f)c.closePath();
    finish(f,s,w);
  }
  function stroke(pts,color,width=1){path(pts,null,color,width)}
  // Periodic Catmull-Rom knots, kept in the same order for every frame.
  function skin(pts,f,s,w=1){
    let n=pts.length;
    c.beginPath();c.moveTo(...pts[0]);
    for(let i=0;i<n;i++){
      let a=pts[(i+n-1)%n],b=pts[i],d=pts[(i+1)%n],e=pts[(i+2)%n];
      c.bezierCurveTo(b[0]+(d[0]-a[0])/6,b[1]+(d[1]-a[1])/6,
        d[0]-(e[0]-b[0])/6,d[1]-(e[1]-b[1])/6,...d);
    }
    c.closePath();finish(f,s,w);
  }
  function jewel(x,y,r,base,hi,edge=dark){
    dot(x,y,r,grad(x-r*.35,y-r*.45,r*1.33,hi,base,edge),edge,max(.7,r*.13));
    arc(x,y,r*.82,3.4,4.9,'#ffffffbb',max(.65,r*.095));
    dot(x-r*.29,y-r*.36,r*.18,'#fffff0e0');
  }
  function core(r,t,tone='#40edc4'){
    dot(0,0,r+2.6,'#0b6064',mint,1.2);
    dot(0,0,r,grad(-4,-4,r*1.33,'#176074','#07263f','#041d31'),dark,1);
    arc(0,0,r*.86,2.9,5.15,'#4ed7cb',1.5);
    arc(0,0,r*.86,.25,1.13,'#c9fff8',1);
    dot(0,0,r*.61,grad(-3,-4,r,'#ffffff',tone,'#12a79b'),frost,1.5);
    dot(-r*.17,-r*.17,r*(.21+.014*cos(t)),frost);
    dot(r*.26,r*.16,r*.11,'#13847899');
    dot(r*.66*cos(t),r*.66*sin(t),r*.061,mint);
  }
  return {dot,egg,arc,path,stroke,skin,band,grad,at,jewel,core};
}

function cell(b,id,t,swim,e){
  const {dot,arc,egg,stroke,path,at,grad,band,jewel,skin,core}=b;
  const lance=id==='harpoon',fringe=id==='stomach',shell=id==='colony';
  const {burst,gulp,hurt}=e;
  const flex=(1-cos(t))*.5*swim;
  const radius=lance?52:shell?52:fringe?57:62;
  const stretch=1+flex*.15+burst*(lance?.16:.29)-hurt*.13;
  const swallow=1+gulp*.19;
  const sx=(lance?1.27:1)*stretch*swallow;
  const sy=(lance?.75:1)*(1-flex*.10-burst*.23+hurt*.08)*swallow;
  function pos(a,scale=1){
    const r=radius*scale*(1+.079*sin(3*a+t)+.065*cos(5*a-2*t+.35)+.035*sin(8*a+t+.4)
      +.022*sin(2*a+2*t)+flex*.05*cos(a));
    return [r*sx*cos(a),r*sy*sin(a)+sin(a*2-t)*flex*3];
  }
  const rim=Array.from({length:48},(_,i)=>pos(i*TAU/48));
  function body(k,fill,edge,w){
    skin(rim.map(([x,y])=>[x*k,y*k]),fill,edge,w)
  }
  if(lance){
    // A traveling bend with a fixed root, one on either side of the tail.
    for(let sign of [-1,1]){
      let pts=[];
      for(let j=0;j<=22;j++){
        let u=j/22;
        pts.push([-34-79*u-4*burst*u,
          sign*(8+19*u+14*sin(5*u-t*2)*u*(1-burst))+(6+6*flex)*u*sin(8*u-2*t)]);
      }
      stroke(pts,dark,9);stroke(pts,'#0ab69f',6.5);stroke(pts,mint,2.1);
    }
    for(let j=-2;j<=2;j++){
      let a=j*.54,[x,y]=pos(a,.735),len=54-abs(j)*2+4*cos(t+j)-6*burst-8*gulp;
      at(x,y,a*1.17,()=>{
        path([[0,-11],[len*.53,-8,len,0],[len*.47,2,0,11]],band(0,-9,0,10,'#fff5be',gold,'#db643b'),dark,2.4);
        stroke([[8,-5],[len*.84,-.8]],'#fffbd4',1.8);
      });
    }
  }
  if(shell){
    for(let j=0;j<8;j++) {
      const a=j*TAU/8+.055*sin(t);
      at(0,0,a,()=>{
        const r=72+2*cos(t*2+j)+gulp*8+hurt*4;
        path([[37,-15],[r-13,-25,r+6,-25,r,0],[r-1,18,r-9,27,36,16]],
          band(41,0,r,0,'#13535d','#47879a','#113344'),dark,3);
        stroke([[r-11,-19],[r+3,-15,r-4,12,r-11,18]],gold,3.4);
        stroke([[r-10,-17],[r-4,-11,r-5,-5]],'#fff1ba',1.8);
        stroke([[r-16,-10],[r-8,-2,r-15,10]],'#8cdddc',1.65);
      },sx,sy);
    }
  }
  if(fringe){
    for(let j=0;j<42;j++) {
      const a=j*TAU/42,[x,y]=pos(a,.91);
      const curl=sin(6*a-3*t),l=23+5*cos(6*a-3*t)+gulp*6;
      at(x,y,a,()=>{
        const h=[[0,0],[9,1,16,curl*12,l,10*curl-4]];
        stroke(h,dark,5.1);stroke(h,'#40d8bd',3.5);stroke(h,mint,1.25);
      });
    }
  }
  body(1.018,'#085363',dark,3.2);
  body(.998,band(-36,-55,40,61,'#c4ffe8','#42eac1','#068975'),mint,2.1);
  body(.928,'#149a91','#11746f',1.4);
  body(.873,grad(-21,-22,92,fringe?'#399e9d':'#49d8a9','#11b899','#067d79','#075862'),mint,1.1);
  body(.799,'#04545830','#06656777',1);
  // Highlights follow material points on the contour, never screen space.
  for(const [start,end] of [[23,31],[34,38],[5,9],[13,15]]) {
    stroke(rim.slice(start,end+1).map(([x,y])=>[x*.967,y*.967]),'#eefff4d9',1.65);
  }
  for(let i=0;i<46;i++){
    const a=i*2.39996+.075*sin(t+i),k=.51+.279*(.5+.5*sin(i*40+.22*cos(t+i)));
    const [x,y]=pos(a,k);
    dot(x,y,.65+1.0*(.5+.5*cos(2*t+i)),i%4?'#bbffdc90':'#036868aa');
  }
  for(let j=0;j<8;j++){
    const a=TAU*j/8+.13+.09*sin(t+j);
    const [x,y]=pos(a,.625+.033*sin(j*3+t));
    let r=(j%3===0?8:5.25)+.7*cos(j*2+t);
    if(lance)r*=.82;
    if(fringe||j%3!==1){
      dot(x,y,r+1.1,fringe?'#2c4768':'#026464','#75fbd4b0',1.3);
      jewel(x,y,r*.77,fringe?'#8c55bb':'#1daba6',fringe?'#f3c5ff':'#beffcf',fringe?'#37225e':'#064c5b');
    } else {
      at(x,y,a+1.6+.19*sin(t),()=>{
        egg(0,0,6,3.4,gold,'#78472f',1.35);
        stroke([[-3.5,-.9],[-2,2,1,-2.5,3.7,.2]],'#a45532',1.2);
      });
    }
  }
  if(gulp>0) {
    for(let j=0;j<10;j++){
      let a=j*TAU/10;
      dot(...pos(a,.73-.39*gulp),3.7*gulp,'#fff5a6');
    }
  }
  if(burst>0){
    for(const s of [-1,1]){
      stroke([[-86,23*s],[-57,31*s,-38,29*s,-18,16*s]],mint,2.3*burst);
    }
  }
  core(17.6,t,'#40edc4');
  if(hurt>0)body(1.005,'rgba(255,95,83,'+(hurt*.29)+')','rgba(255,198,167,'+hurt+')',3.2);
  if(shell)for(const s of [0,PI]){
    const a=t+s,r=96+2*cos(3*t)-burst*7+gulp*1.5;
    at(r*cos(a),r*sin(a),a,()=>{
      let pts=Array.from({length:24},(_,i)=>polar(16.8+1.55*sin(i*TAU/6+t),i*TAU/24));
      skin(pts,'#12bda1',dark,5);skin(pts,grad(-4,-4,23,'#56e7b1','#0a806e'),mint,2.25);
      core(6,t);
    });
  }
}

function rod(b,t) {
  const {at,stroke,arc,skin,band,dot}=b;
  const tail=[];
  for(let i=0;i<=24;i++){
    let u=i/24;
    tail.push([-21-35*u,(4+6*u)*sin(8*u-2*t)]);
  }
  stroke(tail,'#264936',4.4);stroke(tail,'#badd63',2.4);
  function rim(k,fill,edge,w){
    const pts=Array.from({length:36},(_,i)=>{
      let a=TAU*i/36,x=cos(a),y=sin(a);
      // Soft capsule, with no position drift as the tail pushes.
      return [k*32*x,k*16.6*y*(1+.45*x*x)+2.4*(2*x*x-1)*sin(2*t+x)];
    });
    skin(pts,fill,edge,w);
  }
  rim(1,'#73971d','#163831',4);
  rim(.97,band(0,-18,0,16,'#f6ff9f','#caed54','#74aa33'),'#dcff82',1.5);
  rim(.72,'#a2c137','#70922a',1.4);
  let pts=[];
  for(let j=0;j<=22;j++)pts.push([j*1.7-19,4.6*sin(.57*j-2*t)]);
  stroke(pts,'#4d6e32',3.6);
  for(let j=0;j<7;j++)dot(-16+j*5,7*sin(t+j),1.25,'#fff89a');
  stroke([[-18,-10+1.5*sin(t)],[-8,-15,7,-14+sin(t)*2]],'#ffffcd',2.2);
  at(0,0,.08*sin(2*t),()=>{
    arc(0,0,35.5,.64,1.92,'#dafa61',1.9);arc(0,0,35.5,3.78,5.06,'#dafa61',1.9)
  });
}
function hook(b,t,e) {
  const {at,stroke,arc,grad,dot,path,skin}=b;
  for(let i=0;i<9;i++){
    const a=i*TAU/9+t;
    at(0,0,a,()=>{
      const y=4*sin(3*t+2*i)+e.latch*9,x=46+2.1*sin(t*2+i)+4*e.latch;
      const stem=[[19,0],[38,-3,x,y]];
      stroke(stem,'#692839',7);stroke(stem,'#fa6d62',4);
      at(x,y,y*.042,()=>{
        path([[-4,-6],[6,-11,10,-2,5,6],[1,9,-4,8,-5,5],[-.5,3,0,-3,-4,-6]],
          '#ff8077','#6e2e44',2);
        stroke([[1,-5],[5,-4,4,1]],'#ffd4a8',1.6);
      });
    })
  }
  let pts=Array.from({length:36},(_,i)=>polar(28+sin(9*i*TAU/36-t)*1.5,i*TAU/36));
  skin(pts,grad(-6,-10,45,'#ffc692','#ff7066','#b82750'),'#591f38',3);
  dot(0,0,18,'#842747','#ffb688',1.8);
  path(Array.from({length:6},(_,j)=>polar(12,t+j*TAU/6)),'#b73757','#ffd1a7',2.4);
  dot(0,0,4+2*sin(2*t),'#fff4bc');
  arc(0,0,24,3.85,5.02,'#ffd3ae',2.4);
}
function lancer(b,t,e){
  const {at,band,stroke,path,jewel}=b;
  const wind=bump(e.u,.43,.62)*e.chargeOn,thrust=bump(e.u,.68,1,.43)*e.chargeOn;
  for(let s of [-1,1]){
    const tail=[];
    for(let i=0;i<=24;i++){
      let u=i/24;
      tail.push([-18-u*52,s*(8+u*9+u*(11-8*thrust)*sin(7*u-t*3))]);
    }
    stroke(tail,'#592931',6);stroke(tail,gold,3.25);stroke(tail,'#ffebad',1.15);
  }
  at(0,0,0,()=>{
    path([[-33,-23],[10,-12,61,0],[12,14,-33,23],[-21,0]],band(0,-21,0,21,'#ffffcb','#ffd15d','#de7939'),'#5c3330',3.7);
    path([[-23,-13],[31,0],[-23,13],[-10,0]],'#b44839','#f78c44',1.5);
    path([[-8,-6],[24,0],[-8,6]],'#712d3b');
    stroke([[-25,-19],[-7,-12,44,-2]],'#fff9c7',2.5);
    stroke([[-28,-17],[-17,0],[-28,17]],'#803046',3);
    stroke([[-13,-15],[-3,0],[-13,15]],'#994232',2);
    jewel(0,0,5.4+wind*4,'#ff744d','#fff7b5','#7a292e');
    if(wind)path([[-32,-22],[60,0],[-32,22],[-20,0]],'rgba(255,250,202,'+wind*.64+')');
  },1+.035*sin(2*t)-wind*.21+thrust*.13,1-.045*sin(2*t)+wind*.21-thrust*.22);
}

function thorn(b,t,e){
  const {at,dot,path,arc,band,jewel}=b;
  const fold=e.fold;
  for(let j=0;j<10;j++){
    at(0,0,j*TAU/10+t,()=>{
      at(22,0,1.15*fold,()=>{
        const tip=36-18*fold+2*cos(3*t+j);
        path([[-6,-10],[8,-7,tip,13],[8,7,-5,10]],band(2,-5,28,8,'#fff0b7','#ff8765','#bb3553'),'#562239',2.2);
        path([[1,-3],[tip-4,11],[7,0]],'#fff2c2');
      });
    });
  }
  dot(0,0,29,band(0,-30,0,28,'#ffaf7f','#ea5455','#ab2b50'),'#70243c',3.2);
  dot(0,0,19,'#8a2f42',gold,2.3);
  arc(0,0,25,t,t+1.4,'#ffc7a2',3);
  jewel(0,0,10+fold*3,'#fb8546','#ffffb0','#4b243c');
}
function whisker(b,t,e) {
  const {at,stroke,dot,jewel,arc,grad}=b;
  for(let i=0;i<27;i++){
    const a=i*TAU/27+.17*sin(t),curl=4*a-3*t,p=e.pull;
    at(0,0,a,()=>{
      const hairs=[[25,0],[38,4,44,6*sin(curl),50+5*cos(curl)-10*p,-13+9*sin(curl)-15*p]];
      stroke(hairs,line,7);stroke(hairs,'#469bc5',5);stroke(hairs,'#a9f4ff',2);
      dot(hairs[1][4],hairs[1][5],1.65,'#ecfff4');
    });
  }
  dot(0,0,32+e.pull*4,grad(1,-11,48,'#85edff','#2686af','#10395f'),line,3);
  dot(0,0,20+e.pull*6,'#093c52','#93e4fb',2.3);
  for(let j=0;j<8;j++){
    let a=t+j*TAU/8;
    dot(...polar(25+e.pull*5,a),1.9,'#a7ecf9');
  }
  jewel(0,0,12+1.4*sin(t)+e.pull*4,'#55bfcc','#ffffd9');
  arc(0,0,29,3.8,4.95,'#dcfaff',2.5);
  dot(...polar(15,t),4.3,gold,line,1);
}
function ink(b,t,e){
  const {at,grad,skin,dot,jewel,stroke}=b;
  const pts=Array.from({length:36},(_,i)=>{
    let a=i*TAU/36;
    return polar(37+4.8*sin(3*a+t)+1.6*sin(6*a-t),a);
  });
  at(0,0,0,()=>{
    skin(pts,grad(-10,-22,62,'#f7c6ff','#b58dea','#7852bc','#4d3483'),'#341e53',4);
    skin(pts.map(([x,y])=>[x*.89,y*.89]),'#5b3a8711','#f0caff',1.6);
    for(let j=0;j<3;j++){
      const a=j*TAU/3+.85+.26*sin(t);
      jewel(...polar(17+1.9*sin(t+j),a),[11.2,9.4,12.5][j],'#6043ab','#d8a9ff','#3e2462');
    }
    for(let j=0;j<10;j++)dot(...polar(28+.9*cos(t+j),j*TAU/10+.13*sin(t)),1.2,'#ffd9fb');
  },1+e.swell*.27);
  for(let j=0;j<3;j++){
    const a=3.8+.26*sin(t+j)+j*.25;
    jewel(...polar(45+6*j+2*sin(t+j),a),6-j*1.6,'#9d62ca','#efbaff','#382359');
  }
}
function shield(b,t,e){
  const {at,egg,stroke,jewel,band,path}=b;
  for(let j=-1;j<2;j++){
    const tendon=[[-31,j*12],[-47,j*14-5*sin(t*2),-60,j*14+8*sin(t*2)]];
    stroke(tendon,line,5);stroke(tendon,'#9bdaca',2);
  }
  egg(0,0,50,36,band(-8,-32,11,38,'#80ded3','#3b929d','#194865'),line,4);
  egg(0,0,45,32,null,'#b3f0df',1.6);
  for(let i=0;i<4;i++){
    const x=8-i*11+1.6*sin(2*t+i),h=29-i*2.8;
    at(x,0,0,()=>{
      const stripe=[[-9,-h],[9,0],[-9,h]];
      stroke(stripe,'#154956',7.5);stroke(stripe,'#9be4d4',3.7);
    });
  }
  at(0,0,0,()=>{
    path([[6,-35],[32,-39,60,-18,62,0],[60,19,32,38,6,35],[26,0]],
      band(27,-33,51,31,'#fff4b6','#fecc60','#eb893c'),'#55313a',3.4);
    stroke([[17,-29],[42,-28,54,-10,56,0],[55,9,50,16,44,20]],'#fff2b8',2.5);
    stroke([[21,-21],[33,0],[21,21]],'#b76931',2.6);
    jewel(44,0,5.3+e.block*2,'#ff8b50','#fffec5','#854235');
  },1+.09*e.block,1+.18*e.block);
}
function buds(b,t,e){
  const {at,dot,egg,arc,jewel,grad,stroke}=b;
  const d=23+3*sin(t)+26*e.divide,y=8*sin(t);
  at(0,0,.13*sin(t+.75),()=>{
    stroke([[-d,-y],[d,y]],'#842742',18-9*e.divide);
    stroke([[-d,-y],[d,y]],'#f16c64',12-8*e.divide);
    for(const s of [-1,1]){
      at(s*d,s*y,0,()=>{
        let r=24+1.6*cos(2*t+s);
        dot(0,0,r,grad(-8,-6,36,'#ffeda6','#ff8767','#cf4050'),'#702638',3);
        arc(0,0,r-3.1,3.53,5.45,'#ffdeac',2.1);
        dot(0,0,15,gold,'#863138',1.7);
        jewel(0,0,10,'#c84153','#ffad79','#6c2940');
        for(let i=0;i<5;i++)dot(...polar(19,t+s+i*TAU/5),1.45,'#fff0ad');
      });
    }
  });
}
function wheel(b,t,e,direction=1){
  const {at,dot,stroke,path,grad,jewel,arc}=b;
  // The hub stays still while the outer cilia and the inner rotor accelerate.
  const rot=direction*(t+e.turn*TAU/4);
  for(let i=0;i<28;i++){
    let a=i*TAU/28+rot;
    at(0,0,a,()=>{
      const k=sin(4*a-t),d=direction;
      const limb=[[35,0],[48,5*d,55+d*k*3,-2*d,61+3*k,(-15+6*k)*d]];
      stroke(limb,'#912d48',5.2);stroke(limb,'#ff9363',3.6);stroke(limb,'#ffdc85',1.65);
    });
  }
  dot(0,0,44,grad(-14,-17,61,'#ff9061','#bd3c48','#6c2643'),'#52243c',3.5);
  dot(0,0,41,null,'#ffac77',2);
  for(let i=0;i<16;i++) at(0,0,rot+i*TAU/16,()=>{
    path([[23,-2],[37,-9],[39,-1],[24,5]],i%4?'#fa7560':'#ffb362');
    stroke([[28,0],[36,-5]],'#ffd69b',1.25);
  });
  dot(0,0,23,'#361f3a','#ffc468',2.6);
  dot(0,0,18,'#12213a','#fe7157',2);
  arc(0,0,33,3.42,4.93,'#ffe6ba',1.4);
  jewel(0,0,11+4*e.windup+.65*cos(t),'#ffae43','#fffad4','#802337');
}
function boss(b,t,e){
  const {at,egg,grad,band,path,stroke,jewel,dot}=b;
  // Positive X is forward for every directional sprite, including the predator.
  for (const s of [-1,1]){
    const tip=s*39+12*sin(t*2);
    path([[-92,0],[-139,s*4,-131,tip*.25,-173,tip],[-157,s*6,-148,-s*8,-106,0]],
      band(-152,0,-104,0,'#e25d5e','#9c344f'), '#ff9877',2.4);
  }
  for(let j=0;j<4;j++)egg(-111+j*10,0,18,19+j*5,'#a33e50','#ff986d',2.25);
  const h=87+4*cos(t*2);
  path([[103,0],[80,-h*1.3,-64,-h,-114,0],[-64,h,80,h*1.3,103,0]],
    grad(33,-44,153,'#ef775a','#ae3d51','#571e43'),'#ff916a',3.2);
  for(let j=-5;j<=4;j++){
    let x=15*j-6+2.6*sin(j-t*2),hh=63-0.0048*(x-9)**2;
    stroke([[x,-hh], [x-37,-hh*.37,x-37,hh*.37,x,hh]],'#f47d69',2.6);
    stroke([[x+3,-hh*.93], [x-35,-hh*.37,x-35,hh*.37,x+3,hh*.93]],'#762f4c',2);
  }
  egg(-7,0,58,34,'#672541','#f48370',2);
  path([[-65,0],[-27,-35,22,-25,39,0],[22,25,-27,35,-65,0]],'#e66a5a','#ffa773',2.1);
  jewel(-14,0,16.5+2*cos(2*t),'#ffa344','#fff4af','#912c39');
  for(let i=0;i<12;i++)dot(-10+36*cos(i*TAU/12),20*sin(i*TAU/12),1.7,'#ffcd95');
  path([[112,0],[69,-30,41,-21,22,0],[41,21,69,30,112,0]],dark,'#ff9c79',3);
  for(const s of [-1,1]){
    const active=s===-1?e:{windup:0,turn:0};
    at(93,s*54,0,()=>wheel(b,t,active,s),.812);
  }
}
function food(b,t){
  const {dot,jewel,grad,arc}=b;
  dot(0,0,26,grad(0,0,26,'#ffdc86b0','#ffcc5616','#ffaf4400'));
  jewel(0,0,12+1.5*sin(t),'#ffbb40','#fff8bb','#ac5828');
  arc(0,0,16,t,t+1.9,'#fff1a6',1.5);
}
function dart(b,t){
  const {stroke,path,band}=b;
  for(let s of [-1,1])stroke([[3,0],[-8,0,-18,7*s,-39,4*s*cos(t)]],'#61e8c6',2);
  path([[-24,0],[1,-4,4,-13,33,0],[4,13,1,4,-24,0]],band(-24,0,33,0,'#098b79',mint,frost),'#127864',2);
  stroke([[0,0],[28,0]],'#ffffdc',2.65);
}
function moss(b,t){
  const {stroke,path,band,dot}=b;
  const Y=x=>13*sin(t+x*.015)*x*x/12000;
  const edge=side=>Array.from({length:41},(_,j)=>{
    let x=j*5.6-112, r=1-(x/112)**2;
    return [x,Y(x)+side*r*(26+sin(.1*x+t)*1.8)];
  });
  path([...edge(1),...edge(-1).reverse()],band(-30,-29,30,29,'#267661','#136059','#083c44'),'#4bb396',2);
  for(let i=-12;i<=12;i++){
    const x=i*7.5,span=21*(1-(x/105)**2);
    for(let s of [-1,1]){
      stroke([[x,Y(x)],[x+span*.52,Y(x)+s*span*.65,x+span,Y(x+span)+s*span*.86]],'#59a383',1.2);
    }
  }
  stroke(edge(0),'#83c897',2.6);
  for(let j=0;j<15;j++)dot(-75+j*10,Y(-75+j*10)+8*sin(j*8),1.25,'#91d098');
}
const actors={rod,hook,lancer,thorn,whisker,ink,shield,buds,bellmouth:boss,wheel,biomass:food,dart,moss};
// A one-shot can use the continuing swim clock (live) or match the neutral
// rest at both ends (atlas). The latter retains the tangent at both joins.
function draw(c,id,action,seconds,clock=null){
  const item=byId[id],spec=item.clips[action];
  const u=spec.loop?wrap(seconds/spec.duration):clamp(seconds/spec.duration);
  const rotations=spec.duration>=.8?1:0;
  const neutral=TAU*rotations*u+(spec.duration/period-rotations)*sin(TAU*u);
  const t=spec.loop?u*TAU:clock==null?(u===1?0:neutral):TAU*wrap(clock/period);
  const pulse=(name,peak)=>action===name?bump(u,peak):0;
  const e={u,burst:pulse('burst',.4),gulp:pulse('gulp',.32),hurt:pulse('hurt',.27),
    chargeOn:Number(action==='charge'),latch:pulse('latch',.45),pull:pulse('pull',.32),
    swell:pulse('swell',.7),block:pulse('block',.32),divide:pulse('divide',.58),
    fold:action==='fold'?smooth(12*u)*smooth(12-12*u):0,
    windup:pulse('windup',.8),turn:action==='windup'&&u<1?smooth(u):0};
  c.save();c.lineCap='round';c.lineJoin='round';
  const b=brushes(c);
  if(item.group==='Cell')cell(b,id,t,action==='swim'?1:0,e);
  else actors[id](b,t,e);
  c.restore();
}
function sample(spec,sec){
  // One-shots return to the shared neutral tile after their final interval.
  const f=(spec.loop?wrap(sec/spec.duration):clamp(sec/spec.duration))*spec.frames;
  const first=Math.floor(f)%spec.frames;
  return {first,next:(first+1)%spec.frames,mix:f-Math.floor(f)};
}
const api={roster,byId,draw,sample,fps,period};
if(typeof module==='object')module.exports=api;
else host.Pond=api;
})(globalThis);
