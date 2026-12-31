extends Node
## Short, non-musical water and membrane sounds. Prepare all the PCM before play.
const RATE := 24000
var enabled := true
var pool: Array[AudioStreamPlayer] = []
var clips := {}
var next := 0

func _ready() -> void:
    for i in 8:
        var output := AudioStreamPlayer.new()
        add_child(output)
        pool.append(output)
    for name in ["burst","pickup","gulp","feast","latch","clear","hurt","rupture"]:
        clips[name] = _make_effect(name)

func _make_effect(kind: String) -> AudioStreamWAV:
    var result := AudioStreamWAV.new()
    result.format = AudioStreamWAV.FORMAT_16_BITS
    result.mix_rate = RATE
    var n := int(RATE*.34)
    var bytes := PackedByteArray()
    bytes.resize(n*2)
    var rng := RandomNumberGenerator.new()
    rng.seed = 119
    var low := 0.0
    var phase := 0.0
    for i in n:
        var t := float(i)/RATE
        var sample := 0.0
        low = lerpf(low,rng.randf_range(-1.0,1.0),.17)
        if kind == "burst":
            sample = low * sin(PI*minf(1.0,t/.21)) * exp(-7.0*t)*.48
        elif kind == "latch":
            sample = (.20*sin(TAU*t*(670.0-1620.0*t))+.17*low)*exp(-19*t)
        elif kind == "clear":
            sample = (.18*low+.08*sin(TAU*t*(760.0+2300.0*t)))*exp(-13*t)
        elif kind=="hurt" or kind=="rupture":
            var bass := 67.0 if kind=="rupture" else 111.0
            phase += TAU*(bass+136*exp(-40*t))/RATE
            sample = (.34*sin(phase)+.4*low)*exp(-t*(6 if kind=="rupture" else 12))
        elif kind == "pickup":
            sample = sin(TAU*t*(590.0+2250.0*t))*exp(-43.0*t)*.065
        else:
            phase += TAU*(128.0+213.0*(1.0-exp(-23*t)))/RATE
            sample = (.27*sin(phase)+.08*low)*exp(-15.5*t)
            if kind=="feast" and t>.117:
                var dt := t-.117
                sample += (low*.46+sin(dt*TAU*1350)*.055)*exp(-71*dt)
        sample *= smoothstep(0.0,.004,t)*(1.0-smoothstep(.28,.34,t))
        bytes.encode_s16(i*2,roundi(sample*32767))
    result.data = bytes
    return result

func play_cue(cue: String, amount:=0) -> void:
    if not enabled: return
    var player := pool[next]
    next = (next+1)%pool.size()
    player.stream = clips[cue]
    player.pitch_scale = minf(1.45,.89+amount*.063) if amount else 1.0
    player.play()
