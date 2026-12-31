extends Node2D

const MINT := Color("#89ffda")
const WARM := Color("#ffdc85")
const CORE := Color("#dbfff1")
const Strand = preload("res://game/strand.gd")
var game
var bands: Array[Line2D] = []
var echoes: Array[Dictionary] = []

func _ready() -> void:
    # A rounded line mesh joins samples without dark seams at sharp turns.
    for spec in [[19.0,Color("#18e7b21b")],[10.0,Color("#18fac750")],[5.0,Color("#35d6ae")],[2.0,Color("#c7ffdf")]]:
        var band := Line2D.new()
        band.width = spec[0]
        band.default_color = spec[1]
        band.joint_mode = Line2D.LINE_JOINT_ROUND
        band.begin_cap_mode = Line2D.LINE_CAP_ROUND
        band.end_cap_mode = Line2D.LINE_CAP_ROUND
        band.antialiased = true
        band.round_precision = 5
        band.width_curve = Curve.new()
        band.width_curve.add_point(Vector2(0.0,0.20))
        band.width_curve.add_point(Vector2(0.17,0.92))
        band.width_curve.add_point(Vector2(1,1))
        add_child(band)
        bands.append(band)

func clear() -> void:
    echoes.clear()

func close_loop(outline: PackedVector2Array, at: Vector2, now: float, count: int, gain: int, cleared := 0) -> void:
    # Move the score toward the center of the loop, away from the nucleus.
    var middle := Vector2.ZERO
    for p in outline: middle += p
    middle /= outline.size()
    if absf(middle.y-at.y) < 70.0 and absf(middle.x-at.x) < 154.0:
        middle.x = at.x + (154.0 if middle.x >= at.x else -154.0)
    var message := ""
    if count>0: message = "Gulp  ×%d" % count
    elif gain>0: message = "+%d biomass" % gain
    elif cleared>0: message = "Virus cleared" if cleared==1 else "%d viruses cleared" % cleared
    echoes.append({"cleared":cleared,"path":outline,"time":now,"at":at,"label":middle,"message":message,"gain":gain,"count":count})

func refresh() -> void:
    var points: PackedVector2Array = game.line.points
    if points.size()>1 and points[-1] == points[-2]:
        points = points.slice(0,points.size()-1)
    var strength := 0.0
    if points.size()>1:
        strength = clampf((game.line.times[points.size()-1]+Strand.LIFE-game.elapsed)*3.0,0.0,1.0)
    for band in bands:
        band.visible = strength>0
        if band.visible:
            band.points = points
            band.modulate.a = strength
    while not echoes.is_empty() and game.elapsed-echoes[0].time > 1.2:
        echoes.pop_front()
    queue_redraw()

func _pulse(at: Vector2,r: float,alpha: float,color: Color) -> void:
    draw_arc(at,r,0,TAU,64,Color(color,alpha),1.5,true)

func _draw() -> void:
    var clock: float = game.elapsed
    var tip: Vector2 = game.pos
    # A concentric halo reads as part of the amoeba. The solid arc reflects
    # recharge progress; it has no physical effect on the catch.
    var power := clampf(1.0-(game.ready_at-clock)/game.RECHARGE,0.0,1.0)
    var r := 48.0 + .85*sin(4.0*clock)
    if power<1.0:
        _pulse(tip,r,0.28,MINT)
        if power>0.001: draw_arc(tip,r,-PI*.5,-PI*.5+TAU*power,72,MINT,2.3,true)
    else:
        for i in 3:
            var a := PI*2.0*i/3.0+PI*.25
            draw_arc(tip,r,a,a+.35,12,Color(MINT,.58),1.65,true)
    var dash_age: float = clock-game.last_burst
    if dash_age<0.3:
        var u := dash_age/.30
        for sign in [-1,1]:
            var v: Vector2 = game.burst_dir
            var origin: Vector2 = tip+sign*v.orthogonal()*(18.0+8.0*u)
            draw_line(origin-v*20,origin-v*(20+93*sin(u*PI)),Color(MINT,.83*(1-u)),2.3,true)
    var loop: PackedVector2Array = game.line.preview
    if not loop.is_empty():
        var seam_color := MINT if game.preview_count<3 else WARM
        if Geometry2D.triangulate_polygon(loop).size()>0:
            draw_colored_polygon(loop,Color(seam_color,.09))
        draw_dashed_line(loop[0],tip,seam_color,2.3,5.0,true,true)
        _pulse(loop[0],6.4+sin(clock*7),.81,seam_color)
        for rod in game.school:
            if rod.marked:
                var marker: Vector2 = rod.pos-Vector2(0,21)
                draw_polyline(PackedVector2Array([marker+Vector2(-4,-3),marker+Vector2(0,1),marker+Vector2(4,-3)]),seam_color,2,true)
    for echo in echoes:
        var age: float = clock-echo.time
        var color := WARM if echo.count>=3 else MINT
        if age<=.255:
            var weight := smoothstep(0.0,.255,age)
            var outline := PackedVector2Array()
            for p in echo.path: outline.append(p.lerp(tip,weight))
            outline.append(outline[0])
            draw_polyline(outline,Color(color,.23*(1.0-weight)),13,true)
            draw_polyline(outline,Color(CORE,.93*(1.0-weight)),4,true)
        if echo.message == "": continue
        if age<.52:
            var u := age/.52
            _pulse(echo.at,32+u*74,(1.0-u)*.68,color)
            for i in 14:
                var p: Vector2 = echo.at+Vector2.from_angle(TAU*i/14.0+echo.time)*(36+u*(41+25*sin(i*1.6)))
                draw_circle(p,2.3-u,Color(color,1-u),true,-1,true)
