extends Node2D
## A full-size pool underneath translucent moss. The near dust has its own
## slight parallax. None of these decorative layers participates in collision.
const MOSS = preload("res://assets/frames/moss.tres")
const WATER = preload("res://game/water.gdshader")
var bed := ShaderMaterial.new()
var leaf_positions: Array[Vector4] = []
var dust: Array[Vector4] = []
var clock := 0.0
var camera := Vector2.ZERO
var rng := RandomNumberGenerator.new()

func _frond(x: float,y: float,a: float,s: float) -> void:
    leaf_positions.append(Vector4(x,y,a,s))

func _sprig(x: float,y: float,a: float,s: float) -> void:
    for i in 3:
        var turn := a + (i-1)*0.57
        _frond(x+cos(turn)*82*s,y+sin(turn)*82*s,turn,s*(1.0-absf(i-1)*.23))

func setup(extent: Vector2) -> void:
    z_index = -10
    var water := ColorRect.new()
    water.size = extent+Vector2(2,2)
    water.mouse_filter = Control.MOUSE_FILTER_IGNORE
    bed.shader = WATER
    water.material = bed
    water.show_behind_parent = true
    add_child(water)
    rng.seed = 426
    for j in 12:
        for k in 2:
            _sprig(224*j+26,k*extent.y,0.65 if k==0 else -1.3,rng.randf_range(.61,1.15))
    for j in 7:
        _sprig(0,245*j,0.8,rng.randf_range(.63,1.18))
        _sprig(extent.x,245*j,3.6,rng.randf_range(.72,1.18))
    _sprig(619,373,0.92,1.21)
    _sprig(1908,345,2.54,1.35)
    _sprig(1941,1113,-2.69,1.31)
    _sprig(594,1140,-.5,1.16)
    _frond(1292,297,.31,1.1)
    _frond(1514,1229,-.54,1.14)
    for i in 2320:
        dust.append(Vector4(rng.randf_range(-96,extent.x+96),rng.randf_range(-96,extent.y+96),rng.randf_range(0.38,1.5),rng.randf_range(0,TAU)))

func animate(seconds: float, scroll: Vector2) -> void:
    clock = seconds
    camera = scroll
    bed.set_shader_parameter("seconds",clock)
    queue_redraw()

func _draw() -> void:
    var view := Rect2(camera,Vector2(1280,760))
    for m in leaf_positions:
        var p := Vector2(m.x,m.y)
        if not view.grow(176).has_point(p): continue
        var frame := floori(fposmod(clock + .001*m.x + m.y*.001,3.2)*60.0)
        var leaf := MOSS.get_frame_texture("sway",frame%192)
        var size := leaf.get_size()*m.w
        draw_set_transform(p,m.z,Vector2.ONE)
        draw_texture_rect(leaf,Rect2(-size*.5,size),false,Color(.72,.97,.92,.57))
    draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
    var check := view.grow(80)
    for i in dust.size():
        var d := dust[i]
        var p := Vector2(d.x,d.y)
        if not check.has_point(p): continue
        var q := d.w+clock*(.15+d.z*.12)
        p += Vector2(cos(q),sin(q*1.3))*10.5 + (camera-Vector2(640,380))*(1.0-d.z)*.1
        var opacity := .15+.16*(.5+.5*sin(d.x+q))
        if i%19 == 0:
            var r := d.z*4.0
            draw_arc(p,r,0,TAU,18,Color(.43,.86,.77,opacity*.58),1.0,true)
            draw_arc(p,r*.8,3.76,4.6,6,Color(.64,.97,.85,opacity),1.15,true)
        elif i%7 == 0:
            draw_circle(p,d.z*4.0,Color(.34,.84,.7,.034),true,-1,true)
            draw_circle(p,d.z*2.0,Color(.43,.96,.86,.062),true,-1,true)
        else:
            draw_circle(p,d.z,Color(.51,.93,.83,opacity),true,-1,true)
