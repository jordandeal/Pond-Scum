extends Sprite2D
## Use with any one of the shipped SpriteFrames resources. Seeking is deterministic.
## Each instance gets its own two-frame sampler. Call seek_seconds(playhead) from _process.
const MIX = preload("res://motion/frame_mix.gdshader")
var bank: SpriteFrames
var _id := ""
var _rotor := 0
var _steps: Array[Vector2] = []
var _scales: Array[Vector2] = []
var clip: StringName
var _sampler := ShaderMaterial.new()

func _init() -> void:
    centered = true
    region_enabled = true
    texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    _sampler.shader = MIX
    material = _sampler

func select(source: SpriteFrames, animation: StringName) -> void:
    _sampler.set_shader_parameter("deformation", Vector2.ONE)
    _sampler.set_shader_parameter("damage", 0.0)
    bank = source
    clip = animation
    _id = bank.resource_path.get_file().get_basename()
    _rotor = 0
    if _id == "colony":
        _rotor = 1
    if _id in ["hook", "thorn", "wheel"]:
        _rotor = 2
    if _id == "bellmouth":
        _rotor = 3
    _sampler.set_shader_parameter("rotor", _rotor)
    _steps.clear()
    _scales.clear()
    var count := bank.get_frame_count(clip)
    var length := count / bank.get_animation_speed(clip)
    for index in count:
        var u := float(index) / count
        var v := float(index+1) / count
        var change := _angle(v,length) - _angle(u,length)
        var extra := (smoothstep(0.0,1.0,v)-smoothstep(0.0,1.0,u))*TAU/4.0 if clip == &"windup" else 0.0
        _steps.append(Vector2(change+extra,change))
        _scales.append(_shape(v)/_shape(u)-Vector2.ONE)
    seek_seconds(0.0)

func _angle(u: float, length: float) -> float:
    if bank.get_animation_loop(clip):
        return u*TAU
    var turns := 1.0 if length >= 0.8-0.00001 else 0.0
    return TAU * turns * u + (length/1.6-turns) * sin(TAU*u)

func _shape(u: float) -> Vector2:
    if _id not in ["amoeba", "harpoon", "stomach", "colony"]:
        return Vector2.ONE
    var peak := 0.4 if clip == &"burst" else (0.32 if clip == &"gulp" else 0.27)
    var weight := smoothstep(0.0,peak,u) * (1.0-smoothstep(peak,1.0,u))
    match clip:
        &"burst": return Vector2(1.0+weight*(0.16 if _id=="harpoon" else 0.29),1.0-weight*0.23)
        &"gulp": return Vector2.ONE * (1.0+weight*0.19)
        &"hurt": return Vector2(1.0-weight*0.13,1.0+weight*0.08)
        &"swim": return Vector2.ONE + Vector2(0.15,-0.10)*0.5*(1.0-cos(TAU*u))
    return Vector2.ONE

func seek_seconds(seconds: float, repeat_action := false) -> void:
    var n := bank.get_frame_count(clip)
    var cycle := bank.get_animation_loop(clip) or repeat_action
    var f := maxf(0.0, seconds) * bank.get_animation_speed(clip)
    # One-shots end in the same neutral pose as frame zero, never on a
    # held penultimate pose. Only the inspector repeats them.
    if absf(f - roundf(f)) < 0.00001:
        f = roundf(f)
    f = fposmod(f, n) if cycle or f < n else 0.0
    var i := floori(f)
    var j := (i + 1) % n
    var a := bank.get_frame_texture(clip, i) as AtlasTexture
    var b := bank.get_frame_texture(clip, j) as AtlasTexture
    if texture != a.atlas:
        texture = a.atlas
    region_rect = a.region
    _sampler.set_shader_parameter("tile_center", a.region.get_center() / texture.get_size())
    _sampler.set_shader_parameter("tile_half", a.region.size * 0.5)
    _sampler.set_shader_parameter("angular_step", _steps[i])
    _sampler.set_shader_parameter("stretch", _scales[i])
    _sampler.set_shader_parameter("neighbor", (b.region.position - a.region.position) / texture.get_size())
    _sampler.set_shader_parameter("fraction", f - i)
