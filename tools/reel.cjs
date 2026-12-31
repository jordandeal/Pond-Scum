// Two seamless studies drawn from the same rigs as the PNG sheets.
// The figure eight is choreography for evaluating the Gulp, not gameplay.
const fs=require('node:fs'),path=require('node:path'),{once}=require('node:events');
const {spawn}=require('node:child_process');
const {createCanvas}=require('@napi-rs/canvas');
const P=require('../assets/source/pond.js');
const {sin,cos,PI}=Math,T=2*PI;
const folder=path.join(__dirname,'../output/motion');
fs.mkdirSync(folder,{recursive:true});
const TAU=2*PI;
const mod=(n,v)=>n-Math.floor(n/v)*v;
const ease=x=>{x=Math.min(1,Math.max(0,x));return x*x*(3-2*x)};
const lerp=(a,b,u)=>a+(b-a)*u;
function paint(c,id,x,y,s,a,t,action=null,clock=null){
  c.save(); c.translate(x,y);c.rotate(a);c.scale(s,s);
  P.draw(c,id,action||Object.keys(P.byId[id].clips)[0],t,clock);
  c.restore();
}
function circle(c,x,y,r,f){
  c.fillStyle=f;c.beginPath();c.arc(x,y,r,0,T);c.fill();
}
function glow(c,x,y,r,color) {
  const g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,color);g.addColorStop(1,'#00999a00');
  circle(c,x,y,r,g);
}
function water(c,w,h,t,moving){
  const g=c.createRadialGradient(.48*w,.46*h,0,.5*w,.48*h,.62*w);
  g.addColorStop(0,moving?'#0d4a4b':'#0b303a');g.addColorStop(.68,'#052630');g.addColorStop(1,'#031420');
  c.fillStyle=g;c.fillRect(0,0,w,h);
  let seed=1729;
  const random=()=>((seed=(seed*16807)%2147483647)/2147483647);
  const phase=t*T/(moving?6.4:3.2);
  for(let i=0;i<(moving?640:390);i++){
    const size=1.1*random()+.22,theta=random()*T;
    const x=(w+48)*random()-24+(moving?12:0)*size*sin(theta+phase);
    const y=(h+48)*random()-24+(moving?9:0)*size*cos(theta+phase);
    const a=(.15+.65*random())*(moving?.7:.36);
    c.globalAlpha=a;
    if(i%21===0){
      c.strokeStyle='#529692';c.lineWidth=1;
      c.beginPath();c.arc(x,y,size*5,0,T);c.stroke();
    }else circle(c,x,y,size,'#89dcc8');
  }
  c.globalAlpha=1;
}
function shot(c,t){
  water(c,1440,810,t,true);
  const phase=t*T/6.4;
  c.lineCap='round';c.lineJoin='round';
  const flora=[
    [42,170,1.94,-1.09],[154,35,1.69,-.38],[1380,664,1.64,-1.13],[1301,783,1.98,-.24],
    [1078,831,1.17,-2.7],[14,757,1.91,.62],[1414,112,1.72,.89],[1170,-26,1.68,-.32],
    [840,841,1.34,2.76],[225,794,1.54,2.7],[600,-33,1.58,-2.78]
  ];
  c.globalAlpha=.58;
  for(const [x,y,scale,angle] of flora)paint(c,'moss',x,y,scale,angle,t+x);
  c.globalAlpha=1;
  for(const [x,y,s,a,id] of [
    [261,126,.54,.48,'hook'],[657,653,.52,-1.91,'hook'],[1268,147,.42,-.75,'hook'],
    [1332,490,.68,3.35,'shield'],[118,555,.64,-.5,'whisker'],[813,115,.54,2.9,'thorn'],
    [536,719,.68,-1.23,'lancer'],[1018,90,.53,1.33,'buds'],[919,692,.49,-2.09,'hook'],
    [413,85,.48,-.65,'ink']
  ]){
    paint(c,id,x+22*cos(phase+y),y+19*sin(phase+x),s,a+.24*sin(phase+x),t+x*.12);
  }
  for(let i=0;i<24;i++){
    const a=i*T/24;
    const x=720+616*cos(a)+29*sin(phase+5*i),y=405+326*sin(a)+31*cos(phase*2+11*i);
    if(i%4)paint(c,'biomass',x,y,.25+.08*sin(i),0,t+i);
  }
  const pathAt=sec=>{
    sec=mod(sec,6.4);
    const side=sec<3.2?-1:1,part=mod(sec,3.2);
    const u=part/3.2,q=T*(.90*u+.10*ease((part-.40)/.18));
    return [720+side*270*(1-cos(q)),405-218*sin(q),Math.atan2(-218*cos(q),side*270*sin(q))];
  };
  const [x,y,angle]=pathAt(t);
  const elapsed=mod(t,3.2);
  const dash=elapsed>=.40&&elapsed<.58;
  const gulp=elapsed<.40;
  const boost=elapsed<.40?1:1-ease((elapsed-.4)/.18);
  const start=t-elapsed;
  for(let i=0;i<2;i++){
    const s=i===0?-1:1;
    const age=mod(t-3.2*i,6.4),after=age-3.2;
    const pinch=ease(after/.28),regrow=ease((after-.52)/1.8);
    const center=720+s*270;
    const glowLevel=age<=3.2?ease((age-2.45)/.75):1-pinch;
    if(glowLevel>0){
      c.save();c.globalAlpha=glowLevel*.19;
      c.translate(lerp(center,x,pinch),lerp(405,y,pinch));c.scale(1-pinch,1-pinch);
      c.fillStyle='#26cf9d';c.beginPath();c.ellipse(0,0,270,218,0,0,T);c.fill();c.restore();
    }
    const targets=[[-110,1,.75],[-37,-85,-.3],[67,-45,1.05],[112,59,2.1],[-2,103,-1.4],[-59,64,.2]];
    targets.forEach(([ox,oy,a],j)=>{
      const normalX=center+s*ox+sin(phase*2+j*6.9+i*2.3)*21;
      const normalY=405+oy+cos(phase*2+j*2+i*3.7)*16;
      const spawning=after>.42;
      const z=spawning?regrow:1-pinch;
      let px=spawning?normalX+s*(1-regrow)*(324+32*j):lerp(normalX,x,pinch);
      let py=spawning?normalY+(1-regrow)*sin(j+phase)*110:lerp(normalY,y,pinch);
      if(z>.0001){
        c.globalAlpha=z;
        paint(c,'rod',px,py,.53*(spawning?1:z),a+i*1.6+.42*cos(phase*2+j+i)+pinch*(spawning?0:1.6),t+.17*j+.11*i);
        if(glowLevel>0&&after<0){
          c.globalAlpha=glowLevel*ease(-after/.1);
          c.lineWidth=2;c.strokeStyle='#d5ffe4';c.beginPath();
          c.moveTo(px-5,py-24);c.lineTo(px,py-19);c.lineTo(px+5,py-24);c.stroke();
        }
      }
      c.globalAlpha=1;
    });
    if(after>=0&&after<=.28){
      c.save();
      c.globalAlpha=1-pinch;
      c.beginPath();c.ellipse(lerp(center,x,pinch),lerp(405,y,pinch),270*(1-pinch),218*(1-pinch),0,0,T);
      for(const [width,color] of [[22,'#1acbb129'],[11,'#1fe6bb62'],[5.4,'#4cf3b9'],[1.9,'#cdffdc']]){
        c.strokeStyle=color;c.lineWidth=width*(1+pinch);c.stroke();
      }
      c.globalAlpha=(1-pinch)*ease(after/.08);
      for(let j=0;j<20;j++){
        const a=j*T/20;
        const px=lerp(center+cos(a)*209,x,pinch);
        const py=lerp(405+sin(a)*179,y,pinch);
        circle(c,px,py,3,'#fff68a');
      }
      c.restore();
    }
  }
  // Draw the return seam at a fixed point in the water, then pull it shut.
  if(elapsed>2.8){
    c.save();c.globalAlpha=ease((elapsed-2.8)/.17);
    c.strokeStyle='#d5ffdc';c.setLineDash([4,7]);c.lineWidth=2.2;
    c.beginPath();c.moveTo(720,405);c.lineTo(x,y);c.stroke();c.restore();
  }
  const pts=[];
  for(let k=0;k<=142;k++)pts.push(pathAt(start+elapsed*k/142));
  for(let [width,color] of [[22,'#1acbb129'],[11,'#1fe6bb62'],[5.4,'#4cf3b9'],[1.9,'#cdffdc']]){
    c.beginPath();
    pts.forEach(([px,py],i)=>{if(!i)c.moveTo(px,py);else c.lineTo(px,py)});
    c.strokeStyle=color;c.lineWidth=width;c.stroke();
  }
  glow(c,x,y,94,'#2ae3b346');
  if(elapsed<.58){
    c.globalAlpha=boost*ease(elapsed/.055);
    for(let j=0;j<12;j++){
      const a=j*T/12+elapsed,r=44+elapsed*96;
      circle(c,x+r*cos(a),y+r*sin(a),2.5,'#ffd376');
    }
    c.globalAlpha=1;
  }
  if(dash){
    c.globalAlpha=.32*sin(PI*(elapsed-.4)/.18);
    for(let j=1;j<=2;j++){
      const [dx,dy,da]=pathAt(t-j*.042);
      paint(c,'amoeba',dx,dy,.54,da,t,'rest');
    }
    c.globalAlpha=1;
  }
  if(gulp)paint(c,'amoeba',x,y,.68,angle,elapsed,'gulp',t);
  else if(dash)paint(c,'amoeba',x,y,.68,angle,elapsed-.40,'burst',t);
  else paint(c,'amoeba',x,y,.68,angle,t,'rest');
}
function plate(c,t){
  water(c,1600,1000,t,false);
  const font='Segoe UI';
  function txt(s,x,y,size,color,weight='normal',align='center'){
    c.font=weight+' '+size+'px "'+font+'"'; c.fillStyle=color;c.textAlign=align;c.fillText(s,x,y);
  }
  function rule(x,y,X,Y){c.beginPath();c.moveTo(x,y);c.lineTo(X,Y);c.strokeStyle='#255055';c.lineWidth=1.5;c.stroke()}
  txt('POND SCUM',58,73,48,'#cbffdf','900','left');
  txt('Creature guide',1542,72,27,'#98cebf','500','right');
  rule(58,105,1542,105);
  for(let i=0;i<12;i++){
    let id=P.roster[i].id;
    const x=i<4?242+372*i:169+(i%4)*241;
    const y=i<4?274:i<8?618:853;
    const s=i<4?1.25:1.12;
    const action=i<4?'swim':Object.keys(P.byId[id].clips)[0];
    paint(c,id,x,y,s,0,t+.17*i,action);
    txt(P.byId[id].label,x,y+(i<4?176:104),i<4?28:23,i<4?'#b1ffdf':'#e1eee0','600');
  }
  rule(58,488,1542,488);rule(1006,528,1006,952);
  paint(c,'bellmouth',1279,710,1.29,Math.PI,t);
  txt('The Bellmouth',1274,914,30,'#ffbc92','700');
}
async function render(name,w,h,duration,paintFrame){
  const canvas=createCanvas(w,h),ctx=canvas.getContext('2d');
  const draw=i=>paintFrame(ctx,i/60);
  draw(0);
  const first=Buffer.from(canvas.data());
  draw(duration*60);
  const last=canvas.data();
  let difference=0;
  for(let i=0;i<last.length;i++)difference+=Math.abs(last[i]-first[i]);
  if(difference>10000)throw Error(name+' loop does not close cleanly '+difference);
  console.log(name,'loop edge absolute difference',difference);
  draw(name==='gulp'?172:14);
  fs.writeFileSync(path.join(folder,name+'.png'),canvas.toBuffer('image/png'));
  if(process.argv.includes('--stills'))return;
  const output=path.join(folder,name+'.mp4');
  const ff=spawn('ffmpeg',['-loglevel','error','-y','-f','rawvideo','-pixel_format','rgba','-video_size',w+'x'+h,
    '-framerate','60','-i','pipe:0','-an','-c:v','libopenh264','-b:v','12500k','-pix_fmt','yuv420p','-g','96',
    '-movflags','+faststart',output],{stdio:['pipe','ignore','inherit'],windowsHide:true});
  const done=once(ff,'close');
  for(let i=0;i<duration*60;i++){
    draw(i);
    if(!ff.stdin.write(Buffer.from(canvas.data())))await once(ff.stdin,'drain');
  }
  ff.stdin.end();
  const [code]=await done;
  if(code)throw Error('ffmpeg failed with '+code);
  console.log(name,'encoded',60*duration,'frames');
}
(async()=>{
  await render('gulp',1440,810,6.4,shot);
  await render('creatures',1600,1000,3.2,plate);
})().catch(e=>{console.error(e);process.exitCode=1});
