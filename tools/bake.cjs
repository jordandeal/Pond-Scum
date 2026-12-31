// npm run bake   or   node tools/bake.cjs
// One fixed registration per actor. No bounding-box trims or end-frame copies.
'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const {PNG}=require('pngjs');
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const P=require('../assets/source/pond.js');
const root=path.join(__dirname,'../assets');
const testing=process.argv.includes('--check');
const report=[];
const manifest={version:1,forward:'+X',units:'pixels, seconds',actors:{}};
const write=(file,data)=>{
  const dest=path.join(root,file);
  if(testing){assert.ok(fs.readFileSync(dest).equals(Buffer.from(data)),file+' differs from source');return}
  fs.mkdirSync(path.dirname(dest),{recursive:true});
  fs.writeFileSync(dest,data);
};
function check(cond,msg){if(!cond){console.error('FAIL',msg);process.exitCode=1}}
function diff(a,b){
  let sum=0;
  for(let i=0;i<a.length;i+=4){
    let u=a[i+3],v=b[i+3];
    sum+=Math.abs(u-v)+(Math.abs(a[i]*u-b[i]*v)+Math.abs(a[i+1]*u-b[i+1]*v)+Math.abs(a[i+2]*u-b[i+2]*v))/765;
  }
  return sum/255;
}
function scan(a,w,h){
  let margin=Infinity,area=0;
  for(let y=0,i=3;y<h;y++){
    for(let x=0;x<w;x++,i+=4){
      if(a[i]===0)continue;
      area+=a[i]; margin=Math.min(margin,x,y,w-x-1,h-y-1);
    }
  }
  return {margin,area};
}
function bake(actor){
  const {id,label,w,h,group,scale,clips}=actor;
  const record=manifest.actors[id]={label,group,size:[w,h],pivot:[w/2,h/2],scale,clips:{}};
  const supersample=createCanvas(w*2,h*2),src=supersample.getContext('2d');
  const tile=createCanvas(w,h),ctx=tile.getContext('2d');
  ctx.imageSmoothingEnabled=true;ctx.imageSmoothingQuality='high';
  src.translate(w,h);src.scale(2,2);
  function frame(name,time) {
    src.clearRect(-w/2,-h/2,w,h);
    P.draw(src,id,name,time);
    ctx.clearRect(0,0,w,h);ctx.drawImage(supersample,0,0,w,h);
    return ctx.getImageData(0,0,w,h).data;
  }
  const base=frame(Object.keys(clips)[0],0);
  const textures=[],sub=[],animations=[];
  for(const [name,s] of Object.entries(clips)){
    let rate=s.frames/s.duration, n=s.frames;
    let cols=Math.min(Math.floor(4096/w),Math.ceil(Math.sqrt(n*h/w)),n);
    if(id==='bellmouth'&&cols<10)cols=10;
    let rows=Math.ceil(n/cols);
    const W=cols*w,H=rows*h;
    assert(W<=4096&&H<=4096);
    const filename='sprites/'+id+'/'+name+'.png';
    const atlas=new PNG({width:W,height:H});
    record.clips[name]={file:filename,columns:cols,rows,frames:n,seconds:s.duration,loop:s.loop,fps:+rate.toFixed(8)};
    textures.push('[ext_resource type="Texture2D" path="res://assets/'+filename+'" id="'+name+'"]');
    let first=null,last=null,margin=Infinity,deltas=[];
    const frames=[];
    for(let j=0;j<n;j++){
      const x=(j%cols)*w,y=Math.floor(j/cols)*h;
      const buf=frame(name,j*s.duration/n);
      if(!j)first=buf;
      if(j)deltas.push(diff(last,buf));
      const safety=scan(buf,w,h);
      check(safety.area>4000,filename+' empty frame '+j);
      margin=Math.min(margin,safety.margin);
      last=buf;
      const bytes=Buffer.from(buf.buffer,buf.byteOffset,buf.byteLength);
      for(let row=0;row<h;row++)bytes.copy(atlas.data,4*((y+row)*W+x),4*row*w,4*(row+1)*w);
      const ref=name+'_'+j;
      sub.push('[sub_resource type="AtlasTexture" id="'+ref+'"]\natlas = ExtResource("'+name+'")\nregion = Rect2('+[x,y,w,h].join(', ')+')\nfilter_clip = true');
      frames.push('{"duration": 1.0, "texture": SubResource("'+ref+'")}');
    }
    const end=frame(name,s.duration);
    const seam=diff(last,first);
    const maxStep=Math.max(...deltas),minStep=Math.min(...deltas,seam);
    const endpoint=diff(end,first);
    const join=diff(first,base);
    const edge=diff(frame(name,s.duration-1e-6),first);
    check(endpoint<.5&&edge<Math.max(1.5,maxStep*.001),filename+' endpoint '+endpoint+' left limit '+edge);
    check(join<.5,filename+' rest join '+join);
    check(margin>=4,filename+' has '+margin+' transparent border pixels');
    check(minStep>0,filename+' repeated adjacent pose');
    check(seam<maxStep*1.25+1,filename+' unusually large step across seam');
    // The ground truth export uses straight RGBA. Re-open every published atlas.
    if(!testing)write(filename,PNG.sync.write(atlas,{deflateLevel:7}));
    const output=PNG.sync.read(fs.readFileSync(path.join(root,filename)));
    assert.equal(output.width,W);assert.equal(output.height,H);
    assert(output.data.equals(atlas.data),filename+' PNG mismatch');
    const format=n=>Math.round(n*1000)/1000;
    report.push({id,name,n,margin,seam:format(seam),max:format(maxStep),join:format(join),end:format(endpoint)});
    animations.push('{\n"frames": ['+frames.join(',\n')+'],\n"loop": '+s.loop+',\n"name": &"'+name+'",\n"speed": '+rate.toFixed(8)+'\n}');
  }
  const res=['[gd_resource type="SpriteFrames" format=3]',textures.join('\n'),sub.join('\n\n'),'[resource]\nanimations = ['+animations.join(', ')+']\n'].join('\n\n');
  write('frames/'+id+'.tres',res);
  console.log(id, Object.keys(clips).join(' '));
}
for(const actor of P.roster)bake(actor);
write('catalog.json',JSON.stringify(manifest,null,2)+'\n');
console.log('Checked %d atlases and %d frames. Minimum clear border: %d px.',report.length,report.reduce((a,r)=>a+r.n,0),Math.min(...report.map(r=>r.margin)));
console.log('Peak endpoint difference: %s pixel equivalents. Peak seam / maximum internal step: %s.',
  Math.max(...report.map(r=>r.end)),Math.max(...report.map(r=>r.seam/r.max)).toFixed(3));
if(process.argv.includes('--verbose'))console.table(report);
