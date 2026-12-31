extends SceneTree
## godot --headless --path . --script res://game/check.gd
const Strand = preload("res://game/strand.gd")
const Pond = preload("res://game/pond.gd")
var pond: Pond
var failed := 0
var total := 0
var capture := false

func _initialize() -> void:
    call_deferred("_run")

func _check(ok: bool, label: String) -> void:
    total += 1
    if not ok:
        push_error(label)
        failed += 1

func _shot(file: String) -> void:
    if not capture:
        return
    await process_frame
    await RenderingServer.frame_post_draw
    var frame := root.get_texture().get_image()
    _check(frame.save_png("res://tmp/pond/"+file+".png") == OK, "save " + file)

func _geometry() -> void:
    var line := Strand.new()
    line.reset(Vector2.ZERO,0.0)
    line.advance(Vector2(170,0),.5)
    line.advance(Vector2(170,150),1.0)
    line.advance(Vector2(0,150),1.5)
    _check(line.advance(Vector2(0,35),2.0).is_empty(),"35 px stays open")
    _check(not line.preview.is_empty(),"approaching the seam shows a preview")
    var loop := line.advance(Vector2(0,34),2.05)
    _check(loop.size()==1, "half a body closes a Gulp")
    if loop.size()==1:
        _check(Geometry2D.is_point_in_polygon(Vector2(90,95),loop[0]),"interior")
        _check(not Geometry2D.is_point_in_polygon(Vector2(240,100),loop[0]),"exterior")
    _check(line.advance(Vector2(0,-130),2.45).is_empty(),"one reward per catch")
    line.reset(Vector2.ZERO,0)
    line.advance(Vector2(400,0),1)
    _check(line.advance(Vector2.ZERO,2).is_empty(),"doubling back has no area")
    line.reset(Vector2.ZERO,0)
    line.advance(Vector2(145,0),.5)
    line.advance(Vector2(145,130),1)
    line.advance(Vector2(0,130),1.5)
    line.advance(Vector2(0,130),5.1)
    _check(line.advance(Vector2(0,-10),5.5).is_empty(),"stationary trail expires")
    line.reset(Vector2.ZERO,0)
    line.advance(Vector2(400,0),1)
    line.advance(Vector2(400,0),4.0)
    _check(absf(line.points[0].x-200.0)<.1,"trail tail interpolates at 3.5 seconds")
    line.reset(Vector2.ZERO,0)
    line.advance(Vector2(220,0),.6)
    line.advance(Vector2(220,180),1.1)
    line.advance(Vector2(95,180),1.5)
    _check(line.advance(Vector2(95,-44),1.69).size()==1,"swept crossing within one tick")

func _circle(fps: int, clockwise: bool) -> void:
    pond.reset_pool()
    var start := pond.pos
    var center := start + Vector2(122,0)
    var dt := 1.0 / fps
    var marked := 0
    for i in range(1,2*fps+1):
        var angle := PI + (1 if clockwise else -1)*TAU*i/(fps*2.0)
        var next := center+Vector2(122*cos(angle),111*sin(angle))
        pond.simulate(dt,((next-pond.pos)/(pond.SPEED*dt)).limit_length())
        marked = maxi(marked,pond.preview_count)
        if fps==60 and clockwise and i==109:
            await _shot("loop")
    _check(marked==6, "preview the six bacteria at %d fps" % fps)
    _check(pond.eaten==6 and pond.best==6 and pond.last_meal==6, "one six-rod Gulp at %d fps" % fps)
    _check(pond.biomass==21, "six bacteria plus nine motes at %d fps" % fps)
    if fps==60 and clockwise:
        await _shot("swallow")
        for i in 14: pond.simulate(dt,Vector2.ZERO)
        await _shot("gulp")
        pond._pause()
        await _shot("paused")
        pond._pause()
    for i in fps/2: pond.simulate(dt,Vector2.ZERO)
    _check(pond.eaten==6 and not pond.school[0].art.visible,"swallowed bacteria leave the pond")
    _check(pond.pos.distance_to(start)<.1,"return to start at %d fps" % fps)

func _keyboard() -> void:
    pond.reset_pool()
    for leg in [[Vector2.UP,18],[Vector2.RIGHT,36],[Vector2.DOWN,36],[Vector2.LEFT,36]]:
        for i in leg[1]:
            pond.simulate(1.0/60,leg[0])
    for i in 12:
        pond.simulate(1.0/60,Vector2.UP,i==0)
    _check(pond.eaten==6 and pond.ready_at<=pond.elapsed,"Burst crosses last leg and receives instant refund")
    var before := pond.pos
    pond.simulate(.01,Vector2.LEFT,true)
    _check(pond.pos.x<before.x-10,"refunded Burst usable immediately")
    pond._pause()
    var clock := pond.elapsed
    before = pond.pos
    pond.simulate(.1,Vector2.UP,true)
    _check(pond.elapsed==clock and before==pond.pos,"pause freezes clock and movement")
    pond.reset_pool()
    _check(not pond.paused and pond.biomass==0 and pond.eaten==0 and pond.wake.echoes.is_empty(),"reset restarts the pond")
    var unit := pond.school[0]
    var c := unit.pos
    var small := PackedVector2Array([c-Vector2(12,10),c+Vector2(12,-10),c+Vector2(0,18)])
    pond.ready_at = 2.0
    pond._gulp(small)
    pond._gulp(small)
    _check(pond.eaten==1 and pond.biomass==2 and pond.ready_at==2.0, "single catch, no double count or refund")
    for i in 87: pond.simulate(.08,Vector2.LEFT)
    _check(unit.respawn<0.0, "bacteria replenish")
    _check(pond.pos.x==pond.SAFE_EDGE.x and pond.scroll.x==0,"shore and camera bounds")

func _key(code: Key, down: bool) -> void:
    var event := InputEventKey.new()
    event.pressed = down
    event.keycode = code
    event.physical_keycode = code
    Input.parse_input_event(event)
    Input.flush_buffered_events()

func _bindings() -> void:
    pond.reset_pool()
    var start := pond.pos
    _key(KEY_W,true)
    pond._process(.05)
    _key(KEY_W,false)
    _check(pond.pos.y<start.y-20, "W steers up")
    _key(KEY_RIGHT,true)
    _key(KEY_SPACE,true)
    pond._process(.05)
    _key(KEY_SPACE,false)
    _key(KEY_RIGHT,false)
    _check(pond.pos.x>start.x+54 and pond.ready_at>pond.elapsed, "Space bursts along arrow input")
    _key(KEY_ESCAPE,true)
    _key(KEY_ESCAPE,false)
    _check(pond.paused,"Esc pauses")
    _key(KEY_R,true)
    _key(KEY_R,false)
    _check(not pond.paused and pond.pos==start,"R resets while paused")
    var click := InputEventMouseButton.new()
    click.pressed = true
    click.button_index = MOUSE_BUTTON_LEFT
    click.position = Vector2(720,435)
    pond._input(click)
    _check(pond.pointer,"left click begins steering")
    click.pressed = false
    pond._input(click)
    _check(not pond.pointer,"release stops steering")
    click.pressed = true
    click.button_index = MOUSE_BUTTON_RIGHT
    pond._input(click)
    _check(pond.burst_pending,"right click requests Burst")
    pond.reset_pool()
    click.button_index = MOUSE_BUTTON_LEFT
    click.position = Vector2(1235,40)
    pond._input(click)
    _check(pond.paused and not pond.pointer,"pause button does not steer")
    pond.reset_pool()

func _switch() -> void:
    _key(KEY_F,true)
    _key(KEY_F,false)

func _rescue(fps: int) -> void:
    pond.reset_pool()
    var h := pond.hooks
    var dt := 1.0/fps
    var distance := h.living[0].pos.distance_to(pond.pos)
    pond.simulate(dt,Vector2.RIGHT*.03)
    for i in int(fps*.67):
        pond.simulate(dt,Vector2.ZERO)
    _check(h.living[0].pos.distance_to(pond.pos)<distance-45,"viruses close in")
    if fps==60: await _shot("chase")
    for i in int(fps*1.8):
        pond.simulate(dt,Vector2.ZERO)
    _check(h.attached==3 and h.health==5,"three pursuers latch before dealing damage")
    var clock := h.time
    var remains := h.remaining
    pond._pause()
    for i in fps: pond.simulate(dt,Vector2.LEFT,true)
    _check(h.time==clock and h.remaining==remains,"pause stops hook timer")
    pond._pause()
    var center := pond.pos+Vector2(122,0)
    for i in range(1,2*fps+1):
        var angle := PI+TAU*i/(fps*2.0)
        var next := center+Vector2(122*cos(angle),111*sin(angle))
        pond.simulate(dt,((next-pond.pos)/(pond.SPEED*dt)).limit_length())
        if fps==60 and i==103: await _shot("hooked")
    _check(pond.eaten==6 and h.health==5 and h.cleared==3 and h.attached==0,"swimming the starter loop sheds all three hooks at %d fps" % fps)
    for i in int(fps*.31): pond.simulate(dt,Vector2.ZERO)
    if fps==60: await _shot("saved")
    _check(pond.biomass==21 and pond.best==6,"viruses have no food or combo value")

func _contacts(fps: int) -> void:
    var dt := 1.0/fps
    pond.reset_pool()
    var h := pond.hooks
    for v in h.living: v.pos = pond.pos
    pond.simulate(dt,Vector2.RIGHT)
    _check(h.attached==3,"contact while swimming latches")
    for i in range(4*fps-1):
        pond.simulate(dt,Vector2.ZERO)
    _check(h.health==5 and h.remaining<.04,"no damage before four seconds")
    pond.simulate(dt,Vector2.ZERO)
    _check(h.health==4 and h.attached==0,"only one damage on simultaneous expiry")
    var spare := h._spawn(pond.pos,true)
    for i in int(.55*fps): pond.simulate(dt,Vector2.ZERO)
    _check(spare.latched<0,"grace after damage prevents instant relatch")
    for i in int(.4*fps): pond.simulate(dt,Vector2.ZERO)
    _check(spare.latched>=0,"grace ends after 0.8 seconds")
    pond.reset_pool()
    h.living[0].pos = pond.pos + Vector2(103,0)
    for i in int(.22*fps):
        pond.simulate(dt,Vector2.RIGHT if i==0 else Vector2.ZERO,i==0)
    _check(h.attached==0 and h.health==5,"Burst passes through viruses at %d fps" % fps)

func _rules() -> void:
    pond.reset_pool()
    var h := pond.hooks
    var c := h.living[0].pos
    var polygon := PackedVector2Array([c+Vector2(-24,-24),c+Vector2(24,-24),c+Vector2(24,24),c+Vector2(-24,24)])
    pond.ready_at = 2.0
    pond._gulp(polygon)
    _check(h.cleared==1 and h.living.size()==2 and pond.biomass==0 and pond.eaten==0 and pond.ready_at==2.0,"loop removes a loose hook without a food reward")
    h.living[0].pos = pond.pos
    pond.simulate(.01,Vector2.UP)
    c = pond.school[7].pos
    pond._gulp(PackedVector2Array([c+Vector2(-8,-8),c+Vector2(8,-8),c+Vector2(0,10)]))
    _check(h.attached==1 and pond.biomass==1,"gold motes do not shake hooks loose")
    c = pond.school[0].pos
    pond._gulp(PackedVector2Array([c+Vector2(-8,-8),c+Vector2(8,-8),c+Vector2(0,10)]))
    _check(pond.eaten==1 and pond.ready_at==2.0 and h.attached==0,"one bacterium cleanses without Burst refund")
    pond.reset_pool()
    for i in 4:
        h.time = 99.0+i*2.0
        h._reinforce()
    _check(h.living.size()==7,"increasing pressure")
    for v in h.living.slice(3): _check(v.pos.distance_to(pond.pos)>340,"new spawns are distant")

func _survival() -> void:
    _switch()
    var h := pond.hooks
    _check(pond.survival and h.living.size()==3 and h.health==5,"F starts survival")
    for i in 150: pond.simulate(.08,Vector2.ZERO)
    _check(h.time==0.0 and h.attached==0 and h.health==5,"safe until first input")
    await _shot("survival")
    for fps in [30,60,144]:
        await _rescue(fps)
        _contacts(fps)
    _rules()
    # A box traced with keyboard input followed by a dash through the last
    # side must both clear the hook and return the Burst charge.
    pond.reset_pool()
    h.living[0].pos = pond.pos
    for leg in [[Vector2.UP,18],[Vector2.RIGHT,36],[Vector2.DOWN,36],[Vector2.LEFT,36]]:
        for i in leg[1]:
            pond.simulate(1.0/60,leg[0])
    _check(h.attached>0,"one or more hooks before closing the box")
    for i in 12:
        pond.simulate(1.0/60,Vector2.UP,i==0)
    _check(h.attached==0 and h.cleared>0 and h.health==5 and pond.eaten==6 and pond.ready_at<=pond.elapsed,"dash closes a loop, shakes off the hook and refunds the charge")
    pond.reset_pool()
    var seen := false
    for i in 60*60:
        pond.simulate(1.0/60.0,Vector2.UP if i==0 else Vector2.ZERO)
        if h.health==4 and not seen and h.time-h.last_hit>=.11:
            seen = true
            await _shot("damage")
        if h.health==0: break
    var end := h.time
    _check(h.health==0 and end>5 and h.record==end,"unattended run ends and records survival time")
    print("Idle after first stroke: %.2f s" % end)
    for i in 42: pond._process(1.0/60)
    pond.simulate(.1,Vector2.UP,true)
    _check(h.time==end and not pond.hero.visible,"death freezes the game and the cell ruptures")
    await _shot("rupture")
    var click := InputEventMouseButton.new()
    click.button_index = MOUSE_BUTTON_LEFT
    click.pressed = true
    click.position = Vector2(1000,725)
    pond._input(click)
    _check(pond.survival and h.health==5 and h.time==0 and h.cleared==0 and h.attached==0 and h.record==end and pond.hero.visible,"retry returns to full health and retains session best")
    _switch()
    _check(not pond.survival and h.living.is_empty() and not h.visible,"F returns to free swim")

func _run() -> void:
    capture = "--capture" in OS.get_cmdline_user_args()
    if capture:
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp/pond"))
    _geometry()
    pond = load("res://game/free_swim.tscn").instantiate()
    root.add_child(pond)
    pond.set_process(false)
    pond.sounds.enabled = false
    await _shot("entry")
    for fps in [30,60,144]:
        await _circle(fps,true)
        await _circle(fps,false)
        pond.reset_pool()
        var start := pond.pos
        pond.simulate(1.0/fps,Vector2.RIGHT,true)
        for i in int(fps*.4): pond.simulate(1.0/fps,Vector2.ZERO,i==int(fps*.3))
        _check(absf(pond.pos.x-start.x-204.0)<.1,"Burst length and cooldown at %d fps" % fps)
    _keyboard()
    _bindings()
    await _survival()
    print("Pond checks: %d passed, %d failed." % [total-failed,failed])
    quit(1 if failed else 0)
