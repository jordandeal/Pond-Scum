shader_type canvas_item;
render_mode unshaded;

uniform float seconds = 0.0;

float hash(vec2 p) {
    vec3 v = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
    v += dot(v,v.yzx + 33.33);
    return fract((v.x + v.y)*v.z);
}

float noise(vec2 p){
    vec2 i=floor(p);
    vec2 r=fract(p);
    r=r*r*(3.0-2.0*r);
    return mix(mix(hash(i),hash(i+vec2(1,0)),r.x),
               mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),r.x),r.y);
}

void fragment() {
    vec2 px = UV * vec2(2560.0,1520.0);
    float t = seconds * .16;
    vec2 drift = vec2(cos(t)*.32, sin(t)*.28);
    vec2 q = px * .003;
    float grain = noise(px * .43);
    float swell = noise(q * .56 + drift*.37);
    float middle = noise(q*1.48 + drift + swell);
    float film = noise(q*3.33 + middle*.7 + drift.yx*.35);
    float light = clamp(swell*.57 + middle*.35 + film*.08,0.,1.);
    vec3 sea = mix(vec3(.010,.077,.129),vec3(.027,.247,.262),light);
    sea += vec3(.002,.025,.029) * smoothstep(.42,.73,film);
    vec2 to_side = min(UV, 1.-UV)*vec2(2560.,1520.);
    float shore = smoothstep(5.,217.,min(to_side.x,to_side.y)+film*52.);
    sea *= .52+.48*shore;
    sea += (grain - .5) * .008;
    COLOR = vec4(sea,1.);
}
