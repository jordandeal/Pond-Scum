extends Node2D
## Hook viruses share the pond's substeps. The run clock starts on the first
## input, independently of the animation clock used by an idle pond.
const Sprite = preload("res://motion/registered_sprite.gd")
const BANK = preload("res://assets/frames/hook.tres")
const MAX_HP := 5
const FUSE := 4.0
const GRACE := .8
const TOUCH := 29.0
const RED := Color("#ff776c")
const PALE := Color("#ffd9b0")
const MINT := Color("#83ffda")
const MAX_VIRUSES := 9
const EDGE := Vector2(36,82)

class Virus:
    var art := Sprite.new()
    var pos: Vector2
    var velocity := Vector2.ZERO
    var born: float
    var phase: float
    var latched := -1.0
    var angle: float
    var speed: float

var pond
var rng := RandomNumberGenerator.new()
var living: Array[Virus] = []
var ripples: Array[Dictionary] = []
var time := 0.0
var health := MAX_HP
var cleared := 0
var attached := 0
var remaining := FUSE
var last_hit := -10.0
var next_spawn := 0.0
var death_age := 0.0
var record := 0.0

func reset(game) -> void:
    pond = game
    z_index = 3
    for v in living:
        v.art.hide()
        v.art.queue_free()
    living.clear()
    ripples.clear()
    time = 0.0
    health = MAX_HP
    cleared = 0
    attached = 0
    remaining = FUSE
    last_hit = -10.0
    next_spawn = 2.6
    death_age = 0.0
    visible = pond.survival
    if visible:
        rng.seed = 9278
        _spawn(pond.pos+Vector2(-248,24),true)
        _spawn(pond.pos+Vector2(319,-88),true)
        _spawn(pond.pos+Vector2(-80,242),true)
    queue_redraw()

func _spawn(at: Vector2, initial := false) -> Virus:
    var v := Virus.new()
    v.pos = at
    v.born = -1.0 if initial else time
    v.speed = rng.randf_range(.92,1.10)
    v.phase = rng.randf_range(0.0,1.6)
    v.art.select(BANK,&"drift")
    add_child(v.art)
    living.append(v)
    return v

func _reinforce() -> void:
    var limit := mini(MAX_VIRUSES,3+int(time/12.0))
    if time < next_spawn or living.size() >= limit:
        return
    # Enter from different bearings, never on top of the nucleus, including
    # at the shoreline. The new virus grows into view before it can latch.
    var angle := rng.randf_range(0,TAU)
    var radius := rng.randf_range(345.0,450.0)
    for i in 16:
        var p: Vector2 = pond.pos+Vector2.from_angle(angle+i*2.4)*radius
        if p == p.clamp(EDGE,pond.POND-EDGE):
            _spawn(p)
            break
    next_spawn = time+lerpf(1.45,.67,minf(1.0,time/75.0))

func _latch(v: Virus) -> void:
    var offset: Vector2 = v.pos-pond.pos
    v.angle = offset.angle()
    # Spread hooks over the membrane so they don't mask the nucleus.
    for attempt in 10:
        var free := true
        for other in living:
            if other.latched>=0 and absf(angle_difference(v.angle,other.angle))<.64:
                free = false
                break
        if free: break
        v.angle += .72
    v.latched = time
    v.art.rotation = TAU*fposmod(pond.elapsed+v.phase,1.6)/1.6
    v.art.select(BANK,&"latch")
    v.art.z_index = 2
    v.velocity = Vector2.ZERO
    if attached==0: pond.sounds.play_cue("latch")
    attached += 1

func _remove(i: int, hit: bool) -> void:
    var v := living[i]
    if v.latched>=0: attached -= 1
    ripples.append({"at":v.pos,"time":time,"hit":hit})
    v.art.hide()
    v.art.queue_free()
    living.remove_at(i)

func _pursue(v: Virus, dt: float, speed: float, protected: bool) -> void:
    var target: Vector2 = pond.pos-v.pos
    var heading := target.normalized()
    # The small lateral stroke makes the hook weave. Nearby viruses fan out
    # until they are within reach, so a pack can be scooped up together.
    var aim := heading+heading.orthogonal()*.19*sin(time*4.4+v.phase*8.0)
    if target.length_squared()>58.0**2:
        for peer in living:
            if peer==v or peer.latched>=0: continue
            var gap := v.pos-peer.pos
            var d := gap.length()
            if d<62.0:
                aim += gap.normalized()*(1.0-d/62.0)*1.27
    v.velocity = v.velocity.lerp(aim.limit_length()*speed*v.speed,1.0-exp(-dt*6.8))
    v.pos = (v.pos+v.velocity*dt).clamp(EDGE,pond.POND-EDGE)
    if not protected and time-v.born>=.38 and v.pos.distance_squared_to(pond.pos)<=TOUCH*TOUCH:
        _latch(v)

func step(dt: float, dashing: bool) -> void:
    time += dt
    _reinforce()
    var speed := lerpf(162.0,265.0,minf(time/80.0,1.0))
    remaining = FUSE
    for i in range(living.size()-1,-1,-1):
        var v := living[i]
        if v.latched<0:
            _pursue(v,dt,speed,dashing or time-last_hit<GRACE)
        if v.latched<0:
            continue
        var age := time-v.latched
        v.pos = pond.pos+Vector2.from_angle(v.angle+sin(age*3.0)*.065)*31.0
        if age+0.000001<FUSE:
            remaining = minf(remaining,FUSE-age)
            continue
        # Simultaneous expiries drop off together. Only the first can hit.
        var hit := time-last_hit>=GRACE
        _remove(i,hit)
        if hit:
            last_hit = time
            health -= 1
            pond.sounds.play_cue("rupture" if health==0 else "hurt")
            if health==0:
                record = maxf(record,time)
                return

func gulp(polygon: PackedVector2Array, ate_bacterium: bool) -> int:
    var total := 0
    for i in range(living.size()-1,-1,-1):
        var v := living[i]
        if v.latched>=0:
            if not ate_bacterium: continue
        elif not Geometry2D.is_point_in_polygon(v.pos,polygon):
            continue
        _remove(i,false)
        total += 1
    cleared += total
    if total>0:
        pond.sounds.play_cue("clear")
    if attached==0: remaining = FUSE
    return total

func refresh() -> void:
    for v in living:
        v.art.position = v.pos
        var growth := smoothstep(0.0,.36,time-v.born)
        var size := .40*growth
        if v.latched>=0:
            var age := time-v.latched
            size *= 1.0-.42*smoothstep(0.0,.20,age)
            v.art.seek_seconds(age)
        else:
            v.art.seek_seconds(pond.elapsed+v.phase)
        v.art.scale = Vector2.ONE*maxf(.001,size)
    while not ripples.is_empty() and time-ripples[0].time>.38:
        ripples.pop_front()
    queue_redraw()

func _draw() -> void:
    var p: Vector2 = pond.pos
    for v in living:
        if v.latched>=0: continue
        var dir := v.velocity.normalized()
        var strength := clampf(v.velocity.length()/180.0,0.0,1.0)
        if strength>.1:
            for side in [-1,1]:
                var tail: Vector2 = v.pos-dir*22+side*dir.orthogonal()*6.5
                draw_line(tail,tail-dir*(6+13*strength),Color(RED,.48*strength),1.4,true)
        var age := time-v.born
        if age<.42:
            draw_arc(v.pos,39-30*age,0,TAU,44,Color(RED,.8*(1.0-age/.42)),1.7,true)
        if not pond.line.preview.is_empty() and Geometry2D.is_point_in_polygon(v.pos,pond.line.preview):
            var tip := v.pos-Vector2(0,29)
            draw_polyline(PackedVector2Array([tip+Vector2(-5,-4),tip,tip+Vector2(5,-4)]),MINT,2.5,true)
    if attached>0 and health>0:
        var a := -PI/2
        var end := a+TAU*remaining/FUSE
        var color := RED.lerp(PALE,.4+.37*cos(time*12.0)) if remaining<1.3 else RED
        draw_arc(p,58,0,TAU,78,Color("#582c3c"),4.4,true)
        draw_arc(p,58,a,end,78,color,4.0,true)
        draw_circle(p+Vector2.from_angle(end)*58,3.8,PALE,true,-1,true)
    for ripple in ripples:
        var u: float = (time-ripple.time)/.38
        var tint := RED if ripple.hit else MINT
        for j in 8:
            var d := Vector2.from_angle(j*TAU/8.0)
            var tip: Vector2 = ripple.at+d*(11.0+u*39.0)
            draw_line(tip,tip+d*9*(1-u),Color(tint,1.0-u),2.2,true)
    var hit_age := time-last_hit
    if health>0 and hit_age<GRACE:
        draw_arc(p,43.0+hit_age*19,0,TAU,72,Color(PALE,.92*(1-hit_age/GRACE)),3.0,true)
    if health==0:
        var f := minf(death_age/.6,1.0)
        for j in 22:
            var d := Vector2.from_angle(j*TAU/22.0)
            var center := p+d*(12+f*(82.0+26.0*sin(j*5.3)))
            draw_circle(center,4.0*(1.0-f),Color(MINT,1.0-f),true,-1,true)
