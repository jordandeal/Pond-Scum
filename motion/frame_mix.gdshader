shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 neighbor;
uniform vec2 tile_center;
uniform vec2 tile_half;
uniform float fraction : hint_range(0.0, 1.0);
uniform int rotor;
uniform vec2 angular_step;
uniform vec2 stretch;
uniform vec2 deformation = vec2(1.0);
uniform float damage = 0.0;

void vertex() {
    VERTEX *= deformation;
}

// Rotate a sample backwards along its local path before blending frames.
// Otherwise a fast bud or spine appears twice halfway between two poses.
vec2 backtrack(vec2 p, float progress) {
    float radius = length(p);
    float a = 0.0;
    vec2 hub = vec2(0.0);
    if (rotor == 1) {
        // Colony satellites orbit independently of the nucleus and shell.
        a = angular_step.x * smoothstep(72.0, 82.0, radius);
    } else if (rotor == 2) {
        a = angular_step.x * smoothstep(14.0, 26.0, radius);
    } else if (rotor == 3) {
        hub = vec2(93.0, p.y < 0.0 ? -54.0 : 54.0);
        a = (p.y < 0.0 ? -angular_step.x : angular_step.y)
          * (1.0 - smoothstep(53.0, 59.0, distance(p, hub)));
    }
    vec2 d = p - hub;
    vec2 motion = vec2(-d.y, d.x) * a;
    float shell = rotor == 1 ? 1.0 - smoothstep(71.0, 81.0, radius) : 1.0;
    motion += stretch * p * smoothstep(17.0, 36.0, radius) * shell;
    return clamp(p + motion * progress, vec2(0.5)-tile_half, tile_half-vec2(0.5));
}

void fragment() {
    vec2 p = (UV - tile_center) / TEXTURE_PIXEL_SIZE;
    vec2 uv0 = tile_center + backtrack(p, -fraction) * TEXTURE_PIXEL_SIZE;
    vec2 uv1 = tile_center + neighbor + backtrack(p, 1.0 - fraction) * TEXTURE_PIXEL_SIZE;
    vec4 a = texture(TEXTURE, uv0);
    vec4 b = texture(TEXTURE, uv1);
    vec4 mixed = mix(vec4(a.rgb * a.a, a.a), vec4(b.rgb * b.a, b.a), fraction);
    mixed.rgb = mix(mixed.rgb, vec3(1.0,0.42,0.37)*mixed.a, damage);
    COLOR = mixed;
}
