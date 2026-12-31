extends Node2D
const RED := Color("#ff8379")
const WHITE := Color("#e7fff4")
const MINT := Color("#75ffd3")
const PALE := Color("#a3c7c7")
const GOLD := Color("#ffdd85")
const DARK := Color("#031724")
const FOOD = preload("res://assets/frames/biomass.tres")
const RODS = preload("res://assets/frames/rod.tres")
var game
var pill := StyleBoxFlat.new()
var warning := StyleBoxFlat.new()
var regular := SystemFont.new()
var strong := SystemFont.new()
var fade := GradientTexture2D.new()
var key_bg := StyleBoxFlat.new()

func setup(pond) -> void:
    game = pond
    z_index = 20
    for font in [strong,regular]:
        font.font_names = PackedStringArray(["Segoe UI","Arial","sans-serif"])
    strong.font_weight = 700
    regular.font_weight = 500
    fade.gradient = Gradient.new()
    fade.gradient.offsets = PackedFloat32Array([0.0,.43,.8,1.0])
    fade.gradient.colors = PackedColorArray([Color(DARK,.95),Color(DARK,.78),Color(DARK,.13),Color(DARK,0)])
    fade.fill_from = Vector2.ZERO
    fade.fill_to = Vector2.DOWN
    pill.set_corner_radius_all(18)
    pill.bg_color = Color("#061d28ea")
    warning.set_corner_radius_all(15)
    warning.set_border_width_all(1)
    warning.bg_color = Color("#501c2a")
    warning.border_color = RED
    key_bg.set_corner_radius_all(6)
    key_bg.set_border_width_all(1)
    key_bg.bg_color = Color("#0b2935")
    key_bg.border_color = Color("#335561")

static func button_at(p: Vector2) -> int:
    if p.distance_to(Vector2(1183,40))<23: return 0
    if p.distance_to(Vector2(1235,40))<23: return 1
    if Rect2(961,704,164,42).has_point(p): return 2
    return -1

func _label(x: float,y: float,s: String,size: int,color: Color,heavy:=false,center:=false) -> void:
    var font := strong if heavy else regular
    var p := Vector2(x,y)
    if center: p.x -= font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
    draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _key(x: float,y: float,s: String) -> float:
    var w := maxf(28,13+regular.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)
    draw_style_box(key_bg,Rect2(x,y-19,w,28))
    _label(x+w/2,y,s,14,WHITE,false,true)
    return x+w

func _burst(at: Vector2) -> void:
    var life: float = clampf(1.0-(game.ready_at-game.elapsed)/game.RECHARGE,0.0,1.0)
    var col := MINT if life >= 1.0 else PALE
    draw_arc(at,16,0,TAU,46,Color(PALE,.22),2.3,true)
    if life > 0:
        draw_arc(at,16,-PI/2,-PI/2+TAU*life,60,col,2.4,true)
    for x in [-5.0,1.0]:
        draw_polyline(PackedVector2Array([at+Vector2(x-1,-5),at+Vector2(x+4,0),at+Vector2(x-1,5)]),col,2,true)
    _label(at.x+26,at.y+5,"Burst" if life>=1.0 else "%.1f s" % (game.ready_at-game.elapsed),16,col,true)

func _icons() -> void:
    var a := Vector2(1183,40)
    var b := Vector2(1235,40)
    for i in 2:
        var p := a if i==0 else b
        draw_circle(p,20,Color("#195061") if game.hovering==i else Color("#0b2935"),true,-1,true)
        draw_arc(p,20,0,TAU,52,Color("#345960"),1,true)
    draw_colored_polygon(PackedVector2Array([a+Vector2(-10,-3),a+Vector2(-6,-3),a+Vector2(-1,-8),a+Vector2(-1,8),a+Vector2(-6,3),a+Vector2(-10,3)]),WHITE)
    if game.muted:
        draw_line(a+Vector2(3,-4),a+Vector2(10,4),WHITE,1.9,true)
        draw_line(a+Vector2(10,-4),a+Vector2(3,4),WHITE,1.9,true)
    else:
        for r in [5.0,9.0]: draw_arc(a,r,-.82,.82,16,WHITE,1.7,true)
    if game.paused:
        draw_colored_polygon(PackedVector2Array([b+Vector2(-4,-8),b+Vector2(9,0),b+Vector2(-4,8)]),WHITE)
    else:
        draw_line(b+Vector2(-4,-7),b+Vector2(-4,7),WHITE,3,true)
        draw_line(b+Vector2(4,-7),b+Vector2(4,7),WHITE,3,true)

func _rewards() -> void:
    for echo in game.wake.echoes:
        var age: float = game.elapsed-echo.time
        if age < .14 or echo.message == "": continue
        var color := GOLD if echo.count>=3 else MINT
        var a := smoothstep(.14,.24,age)*(1.0-smoothstep(.82,1.18,age))
        var label: Vector2 = echo.label-game.scroll+Vector2(0,4.0-age*28.0)
        label = label.clamp(Vector2(120,108),game.SCREEN-Vector2(120,116))
        var start := label-Vector2(135,0)
        draw_string_outline(strong,start,echo.message,HORIZONTAL_ALIGNMENT_CENTER,270,23,5,Color(.02,.11,.13,.76*a))
        draw_string(strong,start,echo.message,HORIZONTAL_ALIGNMENT_CENTER,270,23,Color(color,a))
        if echo.cleared>0 and echo.gain>0:
            var note := "1 virus cleared" if echo.cleared==1 else "%d viruses cleared" % echo.cleared
            draw_string_outline(strong,start+Vector2(0,-27),note,HORIZONTAL_ALIGNMENT_CENTER,270,15,4,Color(DARK,a))
            draw_string(strong,start+Vector2(0,-27),note,HORIZONTAL_ALIGNMENT_CENTER,270,15,Color(MINT,a))
        if echo.count>0:
            var small := "+%d biomass" % echo.gain
            if echo.count>=3: small += "   ·   Burst ready"
            draw_string_outline(strong,start+Vector2(0,22),small,HORIZONTAL_ALIGNMENT_CENTER,270,14,4,Color(.02,.11,.13,.8*a))
            draw_string(strong,start+Vector2(0,22),small,HORIZONTAL_ALIGNMENT_CENTER,270,14,Color(WHITE,a))

func _time(seconds: float) -> String:
    return "%d:%02d" % [floori(seconds/60),floori(fmod(seconds,60.0))]

func _heart(at: Vector2, full: bool) -> void:
    var path := PackedVector2Array()
    for i in 36:
        var t := TAU*i/36.0
        var s := sin(t)
        path.append(at+.60*Vector2(16*s*s*s,-13*cos(t)+5*cos(2*t)+2*cos(3*t)+cos(4*t)))
    draw_colored_polygon(path,RED if full else Color("#143743"))
    path.append(path[0])
    draw_polyline(path,Color("#ffb3a1") if full else Color("#54707a"),1.1,true)
    if full: draw_circle(at+Vector2(-4.5,-3.5),1.55,Color("#ffddc7"),true,-1,true)

func _survival_stats() -> void:
    var h = game.hooks
    _label(27,30,"HEALTH",11,PALE,true)
    for i in h.MAX_HP:
        _heart(Vector2(37+i*25,49),i<h.health)
    _label(182,30,"BIOMASS",11,PALE,true)
    _label(181,58,str(game.biomass),24,GOLD,true)
    _label(274,30,"EATEN",11,PALE,true)
    _label(273,58,str(game.eaten),24,WHITE,true)
    _label(354,30,"BEST GULP",11,PALE,true)
    _label(353,58,"×%d" % game.best,24,MINT,true)
    for x in [163,255,335]:
        draw_line(Vector2(x,21),Vector2(x,59),Color("#336467"),1)
    _label(640,30,"SURVIVAL",11,PALE,true,true)
    _label(640,58,_time(h.time),24,WHITE,true,true)
    if game.paused or h.health==0: return
    var text := ""
    var tint := WHITE
    if h.attached>0:
        text = "Gulp a green bacterium to shake off all hooks."
        tint = Color("#ffdfc6")
        _label(939,46,"HOOKED  ×%d" % h.attached,16,RED,true,true)
    elif not game.started:
        text = "Swim to start the chase. Circle green bacteria to Gulp."
    elif h.time < 4.0:
        text = "Burst through viruses or trap them in a loop."
    var p: Vector2 = game.pos-game.scroll
    if text!="" and (p.y>179 or absf(p.x-640)>290):
        var w := strong.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+38.0
        draw_style_box(pill,Rect2(640-w/2,79,w,35))
        _label(640,102,text,16,tint,true,true)
    if h.attached>0:
        var countdown := "%.1f s" % (ceilf(h.remaining*10)/10.0)
        var center := Vector2(clampf(p.x,53,1227),p.y+82 if p.y<606 else p.y-83)
        draw_style_box(warning,Rect2(center.x-35,center.y-15,70,30))
        _label(center.x,center.y+6,countdown,17,WHITE,true,true)
    var age: float = h.time-h.last_hit
    if age<.7:
        var opacity := 1.0-smoothstep(.34,.7,age)
        var at := p-Vector2(0,74+age*32)
        if p.y<195 or p.y>=606:
            at = p+Vector2((83+age*32)*(-1.0 if p.x>640 else 1.0),7)
        draw_string_outline(strong,at-Vector2(48,0),"−1",HORIZONTAL_ALIGNMENT_CENTER,96,24,5,Color(DARK,opacity))
        draw_string(strong,at-Vector2(48,0),"−1",HORIZONTAL_ALIGNMENT_CENTER,96,24,Color(RED,opacity))

func _end_screen() -> void:
    var h = game.hooks
    var opacity := smoothstep(.08,.52,h.death_age)
    draw_rect(Rect2(0,0,1280,760),Color(DARK,.87*opacity))
    if opacity <= 0.0: return
    _label(640,225,"S U R V I V A L",15,Color(RED,opacity),true,true)
    _label(640,286,"Cell ruptured",46,Color(WHITE,opacity),true,true)
    _label(640,339,"Survived %s      ·      Best this session %s" % [_time(h.time),_time(h.record)],20,Color(MINT,opacity),true,true)
    var stats := ["BACTERIA EATEN","BEST GULP","VIRUSES CLEARED"]
    var values := [str(game.eaten),"×%d" % game.best,str(h.cleared)]
    for i in 3:
        var x := 456+184*i
        _label(x,400,stats[i],12,Color(PALE,opacity),true,true)
        _label(x,438,values[i],30,Color(WHITE,opacity),true,true)
    _label(640,516,"Press A to try again" if game.pad else "Press R or click to try again",19,Color(WHITE,opacity),true,true)
    _label(640,554,"Gulp one green bacterium before the ring runs out to shed all hooks.",16,Color(PALE,opacity),false,true)

func _pause_screen() -> void:
    draw_rect(Rect2(0,0,1280,760),Color(DARK,.86))
    _label(640,211,"P O N D   S C U M",16,MINT,true,true)
    _label(640,270,"Survival paused" if game.survival else "Free swim paused",42,WHITE,true,true)
    _label(640,328,"Circle bacteria and cross your trail within 3.5 seconds to Gulp.",18,WHITE,false,true)
    _label(640,362,"Three or more bacteria in one Gulp refill Burst.",17,MINT,false,true)
    if game.survival:
        _label(640,407,"A Hook virus takes one heart after four seconds.",17,RED,true,true)
        _label(640,437,"Gulp one green bacterium to shake off all hooks. Burst to dodge loose viruses.",17,WHITE,false,true)
    _label(640,495,"Left stick to swim     •     A to Burst     •     Y to reset" if game.pad else "WASD, arrows or left mouse to swim     •     Space or right mouse to Burst",16,PALE,false,true)
    _label(640,537,"Start to resume     ·     Back to switch modes" if game.pad else "Esc or click to resume     ·     R to reset     ·     M for sound",16,WHITE,false,true)
    _label(640,584,("Back" if game.pad else "F")+" to start "+("Free Swim" if game.survival else "Survival"),16,MINT,true,true)

func _draw() -> void:
    if game.survival:
        var hit_age: float = game.hooks.time-game.hooks.last_hit
        if hit_age<.32: draw_rect(Rect2(0,0,1280,760),Color(RED,.12*(1.0-hit_age/.32)))
    if not game.paused and game.hooks.health>0:
        _rewards()
    draw_texture_rect(fade,Rect2(0,0,1280,100),false)
    draw_set_transform(Vector2(0,760),0,Vector2(1,-1))
    draw_texture_rect(fade,Rect2(0,0,1280,98),false)
    draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
    var clock: float = game.elapsed
    if game.survival:
        _survival_stats()
    else:
        draw_texture_rect(FOOD.get_frame_texture("float",int(clock*60)%96),Rect2(18,17,49,49),false)
        _label(68,31,"BIOMASS",11,PALE,true)
        _label(67,58,str(game.biomass),24,GOLD,true)
        draw_line(Vector2(161,22),Vector2(161,60),Color("#336467"),1)
        draw_texture_rect(RODS.get_frame_texture("swim",int(clock*60)%48),Rect2(168,17,48,48),false)
        _label(217,31,"EATEN",11,PALE,true)
        _label(216,58,str(game.eaten),24,WHITE,true)
        draw_line(Vector2(284,22),Vector2(284,60),Color("#336467"),1)
        _label(304,31,"BEST GULP",11,PALE,true)
        _label(303,58,"×%d" % game.best,24,MINT,true)
    _burst(Vector2(1056,41))
    if not game.survival and game.eaten==0 and not game.paused:
        var hint := "Circle the bacteria and cross your trail to Gulp."
        if game.preview_count>0: hint = "Close the gap to Gulp!"
        _label(640,46,hint,17,WHITE,false,true)
    var x := _key(28,729,"Left stick" if game.pad else "WASD")
    _label(x+10,729,"Swim" if game.pad else "Swim  /  Hold left mouse to steer",15,PALE)
    x = _key(x+(71 if game.pad else 262),729,"A" if game.pad else "Space")
    _label(x+10,729,"Burst",15,PALE)
    var mode_x := _key(973,729,"Back" if game.pad else "F")
    _label(mode_x+10,729,"Free swim" if game.survival else "Survival",15,MINT if game.hovering==2 else PALE)
    _key(1154,729,"Y" if game.pad else "R")
    _label(1191,729,"Reset",15,PALE)
    if game.hooks.health==0:
        _end_screen()
        return
    if game.paused:
        _pause_screen()
    _icons()
