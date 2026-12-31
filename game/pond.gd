extends Node2D
## Pool for testing movement and capture. Everything in the world, including
## fading loops and schools, uses pond coordinates. Only the HUD is in pixels.
const Strand = preload("res://game/strand.gd")
const Hooks = preload("res://game/hooks.gd")
const Cell = preload("res://motion/cell_motion.gd")
const Sprite = preload("res://motion/registered_sprite.gd")
const Water = preload("res://game/water.gd")
const TrailView = preload("res://game/trail_view.gd")
const Interface = preload("res://game/hud.gd")
const Sounds = preload("res://game/sounds.gd")
const CELL_BANK = preload("res://assets/frames/amoeba.tres")
const RODS = preload("res://assets/frames/rod.tres")
const FOOD = preload("res://assets/frames/biomass.tres")
const SCREEN := Vector2(1280,760)
const POND := SCREEN * 2.0
const SPEED := Strand.BODY * 6.0
const BURST_TIME := 0.18
const BURST_LENGTH := Strand.BODY * 3.0
const RECHARGE := 3.0
const SWALLOW_TIME := 0.255
const SAFE_EDGE := Vector2(48,94)
const SCHOOL_EDGE := SAFE_EDGE + Vector2(28,24)
const SEED := 48051

class Drifter:
    var art := Sprite.new()
    var home: Vector2
    var pos: Vector2
    var drift := Vector2.ZERO
    var phase: float
    var size: float
    var food := false
    var intro := false
    var caught := -100.0
    var respawn := -1.0
    var birth := -10.0
    var marked := false

@export var survival := false
var hooks := Hooks.new()
var world := Node2D.new()
var hero := Cell.new()
var water := Water.new()
var line := Strand.new()
var wake := TrailView.new()
var hud := Interface.new()
var sounds := Sounds.new()
var rng := RandomNumberGenerator.new()
var school: Array[Drifter] = []
var pos := POND*0.5
var scroll := Vector2.ZERO
var facing := Vector2.UP
var burst_dir := Vector2.ZERO
var elapsed := 0.0
var last_burst := -100.0
var last_gulp := -100.0
var ready_at := 0.0
var last_meal := 0
var best := 0
var eaten := 0
var biomass := 0
var preview_count := 0
var paused := false
var started := false
var muted := false
var pad := false
var pointer := false
var burst_pending := false
var hovering := -1

func _ready() -> void:
    add_child(world)
    water.setup(POND)
    world.add_child(water)
    world.add_child(wake)
    wake.z_index = 2
    world.add_child(hooks)
    world.add_child(hero)
    hero.select(CELL_BANK,&"swim")
    hero.z_index = 4
    add_child(hud)
    add_child(sounds)
    hud.setup(self)
    wake.game = self
    reset_pool()

func _add_swimmer(home: Vector2, food: bool, intro := false) -> void:
    var rod := Drifter.new()
    rod.home = home.clamp(SCHOOL_EDGE,POND-SCHOOL_EDGE)
    rod.food = food
    rod.intro = intro
    rod.size = rng.randf_range(0.29,0.39) if food else rng.randf_range(0.39,0.49)
    rod.phase = rng.randf_range(0.0,TAU)
    rod.art.select(FOOD if food else RODS, &"float" if food else &"swim")
    world.add_child(rod.art)
    school.append(rod)

func _populate() -> void:
    rng.seed = SEED
    var center := POND*0.5
    var nest := center+Vector2(122,0)
    for offset in [Vector2(-45,-17),Vector2(-17,-45),Vector2(29,-27),Vector2(54,6),Vector2(4,36),Vector2(-36,29)]:
        _add_swimmer(nest+offset,false,true)
    # Food hints at the first turn. None of these motes count toward the
    # three-creature Burst refund.
    for index in range(1,10):
        var a := PI+float(index)*TAU/10.0
        _add_swimmer(nest+Vector2(122*cos(a),111*sin(a)),true,true)
    var anchors: Array[Vector2] = [
        Vector2(-340,-145),Vector2(392,-200),Vector2(-246,197),
        Vector2(384,180),Vector2(-578,66),Vector2(34,-468),Vector2(-16,475)
    ]
    for j in range(-1,2):
        for side in [-1,1]:
            anchors.append(Vector2(775*side,393*j+53*side))
            anchors.append(Vector2(1064*side,452*j-30*side))
    for side in [-1,1]:
        for i in range(-2,3):
            anchors.append(Vector2(i*296+41*side,584*side))
    for anchor in anchors:
        var n := rng.randi_range(4,8)
        var phase := rng.randf_range(0,TAU)
        for i in n:
            var r := 0.0 if i == 0 else rng.randf_range(38.0,76.0)
            var v := Vector2.from_angle(phase+i*TAU/(n-1))*r
            _add_swimmer(center+anchor+v,false)
    for j in 89:
        var p := Vector2(rng.randf_range(92,POND.x-92),rng.randf_range(122,POND.y-122))
        if p.distance_to(nest)>183 and p.distance_to(center)>96:
            _add_swimmer(p,true)

func reset_pool() -> void:
    get_window().title = "Pond Scum  |  " + ("Survival" if survival else "Free swim")
    if school.is_empty():
        _populate()
    rng.seed = SEED+1
    elapsed = 0.0
    last_gulp = -100.0
    last_burst = -100.0
    ready_at = 0.0
    last_meal = 0
    best = 0
    eaten = 0
    biomass = 0
    pointer = false
    started = false
    paused = false
    burst_pending = false
    pos = POND*0.5
    scroll = pos-SCREEN*0.5
    facing = Vector2.UP
    hero.rotation = facing.angle()
    hero.scale = Vector2.ONE * (Strand.BODY / 124.0)
    hero.visible = true
    hooks.reset(self)
    line.reset(pos,elapsed)
    wake.clear()
    for item in school:
        item.pos = item.home
        item.drift = Vector2.ZERO
        item.respawn = -1.0
        item.birth = -10.0
        item.caught = -100.0
        item.art.rotation = item.phase
    _present()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
        pointer = false
        burst_pending = false
        if started and hooks.health>0:
            paused = true
            hud.queue_redraw()

func _switch_mode() -> void:
    survival = not survival
    reset_pool()

func _pause() -> void:
    if hooks.health==0: return
    paused = not paused
    burst_pending = false
    pointer = false
    hud.queue_redraw()

func _toggle_sound() -> void:
    muted = not muted
    sounds.enabled = not muted
    hud.queue_redraw()

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        pad = false
        match event.keycode:
            KEY_SPACE:
                if hooks.health==0: reset_pool()
                else: burst_pending = not paused
            KEY_F: _switch_mode()
            KEY_ESCAPE, KEY_P: _pause()
            KEY_M: _toggle_sound()
            KEY_R: reset_pool()
    if event is InputEventJoypadButton and event.pressed:
        pad = true
        if event.button_index == JOY_BUTTON_A:
            if hooks.health==0: reset_pool()
            else: burst_pending = not paused
        if event.button_index == JOY_BUTTON_BACK: _switch_mode()
        if event.button_index == JOY_BUTTON_START: _pause()
        if event.button_index == JOY_BUTTON_Y: reset_pool()
    if event is InputEventMouseMotion:
        var button := -1 if hooks.health==0 else Interface.button_at(event.position)
        if hovering != button:
            hovering = button
            Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button>=0 else Input.CURSOR_ARROW)
            hud.queue_redraw()
    if event is InputEventMouseButton:
        pad = false
        if hooks.health==0:
            if event.button_index==MOUSE_BUTTON_LEFT and event.pressed and hooks.death_age>.44:
                reset_pool()
            return
        if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
            burst_pending = not paused
        if event.button_index == MOUSE_BUTTON_LEFT:
            pointer = false
            if event.pressed:
                match Interface.button_at(event.position):
                    0: _toggle_sound()
                    1: _pause()
                    2: _switch_mode()
                    _:
                        if paused: _pause()
                        else: pointer = true

func _steer() -> Vector2:
    var k := Vector2(
        float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
        float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
    if k != Vector2.ZERO:
        pad = false
        return k.normalized()
    for device in Input.get_connected_joypads():
        var v := Vector2(Input.get_joy_axis(device,JOY_AXIS_LEFT_X),Input.get_joy_axis(device,JOY_AXIS_LEFT_Y))
        if v.length() > 0.18:
            pad = true
            return v.normalized()*clampf((v.length()-0.18)/0.82,0.0,1.0)
    if pointer:
        var aim := get_global_mouse_position()+scroll-pos
        if aim.length()>4:
            return aim.normalized()*minf(1.0,aim.length()/37.0)
    return Vector2.ZERO

func _process(delta: float) -> void:
    if paused:
        return
    if hooks.health==0:
        if hooks.death_age<1.0:
            hooks.death_age += delta
            var f := smoothstep(0.0,.34,hooks.death_age)
            hero.scale = Vector2.ONE * (Strand.BODY/124.0)*(1.0-f)
            hero.visible = f<1
            for v in hooks.living:
                if v.latched>=0: v.art.modulate.a = 1.0-f
            hooks.queue_redraw()
            hud.queue_redraw()
        return
    simulate(minf(delta,0.1),_steer(),burst_pending)
    burst_pending = false

func simulate(dt: float, steer: Vector2, request_burst := false) -> void:
    if paused or hooks.health==0:
        return
    if steer.length_squared()>0.0 or request_burst:
        started = true
    if steer.length_squared()>0.0:
        facing = steer.normalized()
    if request_burst and elapsed >= ready_at-0.000001 and elapsed-last_burst >= BURST_TIME-0.000001:
        burst_dir = facing
        last_burst = elapsed
        ready_at = elapsed+RECHARGE
        sounds.play_cue("burst")
    # Subdivide long frames by distance. Integrate the precise fraction of a
    # frame spent in Burst, including when its end falls between display ticks.
    var target_time := elapsed + dt
    var count := maxi(1,ceili(dt * (BURST_LENGTH/BURST_TIME if elapsed-last_burst < BURST_TIME else SPEED) / Strand.STEP))
    for substep in count:
        var step := dt/count
        var dash_dt := clampf(last_burst + BURST_TIME - elapsed,0.0,step)
        var motion := burst_dir*(BURST_LENGTH * dash_dt / BURST_TIME) + steer*SPEED*(step-dash_dt)
        pos = (pos+motion).clamp(SAFE_EDGE,POND-SAFE_EDGE)
        elapsed += step
        for loop in line.advance(pos,elapsed):
            _gulp(loop)
        if survival and started:
            hooks.step(step,dash_dt>0.0)
            if hooks.health==0:
                burst_pending = false
                pointer = false
                _present()
                return
    elapsed = target_time
    var heading := burst_dir if elapsed-last_burst < BURST_TIME else facing
    hero.rotation = lerp_angle(hero.rotation,heading.angle(),1.0-exp(-16.0*dt))
    _drift(dt)
    # A small follow window keeps the camera still during a tight turn.
    var offset := pos-scroll-SCREEN*0.5
    var outside := offset-offset.clamp(Vector2(-246,-125),Vector2(246,125))
    scroll = (scroll+outside*(1.0-exp(-10.0*dt))).clamp(Vector2.ZERO,POND-SCREEN)
    _present()

func _drift(dt: float) -> void:
    var collected := false
    for item in school:
        if item.respawn>=0:
            if elapsed < item.respawn or item.home.distance_squared_to(pos) < 105.0**2:
                continue
            item.respawn = -1.0
            item.birth = elapsed
            item.pos = item.home
            item.drift = Vector2.ZERO
        var q := item.phase
        var t := elapsed * 0.73 + q
        if item.food:
            item.pos = item.home+Vector2(cos(t),sin(t*1.29+q))*4.0
            if pos.distance_squared_to(item.pos) < 34.0**2:
                _take(item)
                biomass += 1
                collected = true
            continue
        var radius := 8.0 if item.intro else 24.0
        var here := item.home + Vector2(sin(t),cos(t*1.39+q))*radius
        var to_player := pos-item.pos
        var current := Vector2(cos(t*.66),sin(t*.84))*9.0
        if started and not item.intro and to_player.length_squared()<205.0**2:
            var pull := clampf((to_player.length()-45.0)/76.0,-0.45,1.0)
            current += to_player.normalized()*pull*35.0
        var desire := current + (here-item.pos)*0.52
        item.drift = item.drift.lerp(desire,1.0-exp(-dt*4.0))
        item.pos = (item.pos + item.drift*dt).clamp(SCHOOL_EDGE,POND-SCHOOL_EDGE)
        if item.drift.length_squared()>4.0:
            item.art.rotation = lerp_angle(item.art.rotation,item.drift.angle(),1.0-exp(-5.0*dt))
    if collected:
        sounds.play_cue("pickup")

func _take(item: Drifter) -> void:
    item.caught = elapsed
    item.respawn = elapsed + (10.0 if item.food else rng.randf_range(3.8,5.2))
    item.marked = false

func _gulp(polygon: PackedVector2Array) -> void:
    var count := 0
    var bonus := 0
    for item in school:
        if item.respawn>=0.0 or not Geometry2D.is_point_in_polygon(item.pos,polygon):
            continue
        _take(item)
        if item.food: bonus += 1
        else: count += 1
    var gain := 2*count+bonus
    var feast := count>=3
    if feast: ready_at = elapsed
    if gain>0:
        biomass += gain
        eaten += count
        best = maxi(count,best)
        last_meal = count
        last_gulp = elapsed
        sounds.play_cue("feast" if feast else "gulp",count)
    var cleared := hooks.gulp(polygon,count>0) if survival else 0
    wake.close_loop(polygon,pos,elapsed,count,gain,cleared)

func _present() -> void:
    world.position = -scroll
    water.animate(elapsed,scroll)
    hero.position = pos
    hero.pose_at(elapsed,elapsed-last_burst,elapsed-last_gulp,hooks.time-hooks.last_hit)
    if survival: hooks.refresh()
    preview_count = 0
    var visible_area := Rect2(scroll-Vector2(90,90),SCREEN+Vector2(180,180))
    for item in school:
        var shrinking := item.respawn>=0.0
        var age := elapsed-item.caught
        item.art.visible = (not shrinking or age<SWALLOW_TIME) and visible_area.has_point(item.pos)
        item.marked = false
        if not item.art.visible:
            continue
        var f := smoothstep(0.0,SWALLOW_TIME,age) if shrinking else 0.0
        var growth := smoothstep(0.0,0.38,elapsed-item.birth)
        item.art.position = item.pos.lerp(pos,f)
        item.art.scale = Vector2.ONE*item.size*(1.0-f*.98)*maxf(.01,growth)
        item.art.seek_seconds(elapsed+item.phase)
        if not shrinking and not item.food and not line.preview.is_empty() and Geometry2D.is_point_in_polygon(item.pos,line.preview):
            item.marked = true
            preview_count += 1
    wake.refresh()
    hud.queue_redraw()
