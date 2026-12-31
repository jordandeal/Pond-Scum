extends Node2D
## Pond Scum motion viewer. The entire bank is loaded once before the clock starts.
const Registered = preload("res://motion/cell_motion.gd")
const ICE = Color("#e7fff5")
const MINT = Color("#76f5c8")
const SOFT = Color("#99b7b8")
const LINE = Color("#1a3a43")
const INK = Color("#061a23")
const SPEEDS = [0.25, 0.5, 1.0, 1.5]
var library: Dictionary
var ids: Array
var banks := {}
var selection := 0
var active := 0
var sequence := false
var clock := 0.0
var speed_index := 2
var paused := false
var pivot := false
var zoom := 1.0
var specimen := Registered.new()
var buttons: Array = []
var overlay: Node2D
var font: Font
var _first_frame := true

func _ready() -> void:
    font = ThemeDB.fallback_font
    library = JSON.parse_string(FileAccess.get_file_as_string("res://assets/catalog.json")).actors
    ids = library.keys()
    for key in ids:
        banks[key] = load("res://assets/frames/" + key + ".tres")
    add_child(specimen)
    specimen.position = Vector2(791, 353)
    overlay = Node2D.new()
    add_child(overlay)
    overlay.draw.connect(_guides)
    _choose(0, 0)

func _choose(actor: int, animation: int) -> void:
    selection = posmod(actor, ids.size())
    var clips: Array = library[ids[selection]].clips.keys()
    var cell := str(library[ids[selection]].group) == "Cell"
    active = posmod(animation, clips.size() + int(cell))
    sequence = active == clips.size()
    specimen.select(banks[ids[selection]], "swim" if sequence else clips[active])
    clock = 0.0
    _sample()

func _sample() -> void:
    var info: Dictionary = library[ids[selection]]
    var duration: float = info.clips[specimen.clip].seconds
    clock = fposmod(clock, duration)
    if duration-clock < 0.0000001:
        clock = 0.0
    var ratio: float = minf(490.0 / info.size[1], 710.0 / info.size[0])
    specimen.scale = Vector2.ONE * minf(4.0, ratio) * zoom
    if sequence:
        specimen.pose_at(clock, clock-0.82, clock-0.4, clock-1.14)
    else:
        specimen.seek_seconds(clock, true)
    queue_redraw()
    overlay.queue_redraw()

func _process(delta: float) -> void:
    if _first_frame:
        _first_frame = false
        return
    if not paused:
        clock += delta * SPEEDS[speed_index]
        _sample()

func _step(direction: int) -> void:
    paused = true
    var rate: float = library[ids[selection]].clips[specimen.clip].fps
    clock = (floor(clock * rate + 0.00001) + direction) / rate
    _sample()

func _guides() -> void:
    if pivot:
        var p := specimen.position
        var half := specimen.region_rect.size * specimen.scale * 0.5
        overlay.draw_rect(Rect2(p - half, half * 2), Color("#86c6bba5"), false, 1.0)
        for axis in [Vector2.RIGHT, Vector2.DOWN]:
            overlay.draw_line(p - axis * 32, p + axis * 32, Color.BLACK, 3, true)
            overlay.draw_line(p - axis * 32, p + axis * 32, ICE, 1, true)
        overlay.draw_arc(p, 11, 0, TAU, 40, ICE, 1.5, true)

func _text(x: float, y: float, s: String, sz: int, color: Color = ICE) -> void:
    draw_string(font, Vector2(x,y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, color)

func _pill(x: float, y: float, w: float, s: String, cmd: String, picked: bool) -> void:
    var r := Rect2(x, y, w, 36)
    buttons.append([r, cmd])
    draw_rect(r, MINT if picked else LINE)
    draw_string(font, r.position+Vector2(0,24),s,HORIZONTAL_ALIGNMENT_CENTER,w,15,INK if picked else ICE)

func _draw() -> void:
    if ids.is_empty():
        return
    buttons.clear()
    draw_rect(Rect2(0, 0, 1280, 760), INK)
    draw_rect(Rect2(0, 0, 300, 760), Color("#08141c"))
    _text(24, 40, "POND SCUM", 24, MINT)
    _text(24, 64, "Animation library", 15, SOFT)
    for i in ids.size():
        var meta: Dictionary = library[ids[i]]
        var y := 82 + 38 * i
        var rect := Rect2(12, y, 276, 36)
        buttons.append([rect, "select" + str(i)])
        if i == selection:
            draw_rect(rect, LINE)
            draw_rect(Rect2(12, y, 3, 36), MINT)
        var frames: SpriteFrames = banks[ids[i]]
        var tex := frames.get_frame_texture(meta.clips.keys()[0], 0)
        var scale_icon := 39.0 / maxf(meta.size[0],meta.size[1])
        var size: Vector2 = tex.get_size() * scale_icon
        draw_texture_rect(tex,Rect2(Vector2(43,y+18)-size/2,size),false)
        _text(78, y+24, meta.label, 16, ICE if i == selection else SOFT)
    var info: Dictionary = library[ids[selection]]
    var data: Dictionary = info.clips[specimen.clip]
    _text(336, 48, info.label, 31)
    _text(337, 76, "%d × %d px     /     %.2f s" % [info.size[0],info.size[1],data.seconds], 15, SOFT)
    _pill(1005, 32, 104, "Pivot   P", "pivot", pivot)
    _pill(1120, 32, 124, "Zoom   Z", "zoom", zoom != 1.0)
    for i in 120:
        var a := i * 2.399963
        var r := 40 + fmod(i * 41, 360)
        var p := Vector2(792,354)+Vector2(cos(a)*r,sin(a)*r*0.58)
        draw_circle(p, 0.9 + (i%3)*0.38, Color("#244451"))
    var x := 337.0
    for i in info.clips.size():
        _pill(x, 590, 104, str(info.clips.keys()[i]).capitalize(), "clip"+str(i), active == i)
        x += 112
    if info.group == "Cell":
        _pill(x,590,104,"Sequence","clip5",sequence)
    var f: float = clock / data.seconds
    _text(1030,614, "%03d / %03d     %s" % [1+floori(f*data.frames + 0.000001), data.frames, "Loop" if data.loop else "Action"], 16, MINT)
    draw_rect(Rect2(337,653,906,4), LINE)
    draw_rect(Rect2(337,653,906*f,4), MINT)
    draw_circle(Vector2(337+906*f,655),6,ICE)
    _pill(337, 683, 114, "Play" if paused else "Pause","play",paused)
    _pill(460, 683, 50, "<","prev",false)
    _pill(519, 683, 50, ">","next",false)
    _pill(578, 683, 88, str(SPEEDS[speed_index])+"×","speed",speed_index != 2)
    _text(714,706,"Space   Play / pause      Arrows   Step      Tab   Next clip",15,SOFT)

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed:
        match event.keycode:
            KEY_UP: _choose(selection-1,0)
            KEY_DOWN: _choose(selection+1,0)
            KEY_TAB: _choose(selection,active+1)
            KEY_SPACE: paused = not paused
            KEY_P: pivot = not pivot
            KEY_Z: zoom = 0.5 if zoom == 1 else 1.0
            KEY_LEFT: _step(-1)
            KEY_RIGHT: _step(1)
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        for entry in buttons:
            if entry[0].has_point(event.position):
                var cmd: String = entry[1]
                if cmd.begins_with("select"): _choose(int(cmd.substr(6)),0)
                if cmd.begins_with("clip"): _choose(selection,int(cmd.substr(4)))
                if cmd == "play": paused = not paused
                if cmd == "prev": _step(-1)
                if cmd == "next": _step(1)
                if cmd == "pivot": pivot = not pivot
                if cmd == "zoom": zoom = 0.5 if zoom == 1 else 1.0
                if cmd == "speed": speed_index = (speed_index + 1) % SPEEDS.size()
    if event is InputEventMouseButton or event is InputEventMouseMotion:
        if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Rect2(337,640,907,30).has_point(event.position):
            paused = true
            clock = minf(.999999,(event.position.x-337)/906.0) * library[ids[selection]].clips[specimen.clip].seconds
    _sample()
