extends "res://motion/registered_sprite.gd"
## Continuous motion option for the four cells. Select "swim" once and
## supply elapsed times. The original frame cycle never needs to restart.
## The node's pivot, world position, transform scale and hitbox stay fixed.
func _weight(age: float, duration: float, peak: float) -> float:
    if age <= 0.0 or age >= duration:
        return 0.0
    var u := age / duration
    return smoothstep(0.0,peak,u) * (1.0-smoothstep(peak,1.0,u))

func pose_at(swim_time: float, burst_age := -1.0, gulp_age := -1.0, hurt_age := -1.0) -> void:
    seek_seconds(swim_time)
    var burst := _weight(burst_age,0.18,0.4)
    var gulp := _weight(gulp_age,0.4,0.32)
    var hurt := _weight(hurt_age,0.3,0.27)
    var x := 1.0 + burst*(0.16 if _id=="harpoon" else 0.29) - hurt*0.13
    var y := 1.0 - burst*0.23 + hurt*0.08
    _sampler.set_shader_parameter("deformation", Vector2(x,y)*(1.0+0.19*gulp))
    _sampler.set_shader_parameter("damage", 0.32*hurt)
