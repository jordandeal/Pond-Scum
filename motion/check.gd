extends SceneTree
# Run after --import with --headless --script res://motion/check.gd.
var failed := false
var checked := 0

func _initialize() -> void:
    call_deferred("_test")

func require(ok: bool, msg: String) -> void:
    if not ok:
        failed = true
        push_error(msg)

func _test() -> void:
    var scene = load("res://motion/viewer.tscn").instantiate()
    root.add_child(scene)
    scene.paused = true
    await process_frame
    await process_frame
    var actors: Dictionary = scene.library
    var count := 0
    var frames := 0
    for a in actors.size():
        var key: String = scene.ids[a]
        var meta: Dictionary = actors[key]
        var bank: SpriteFrames = scene.banks[key]
        var size := Vector2(meta.size[0],meta.size[1])
        for k in meta.clips.size():
            var action: String = meta.clips.keys()[k]
            var clip: Dictionary = meta.clips[action]
            var msg := key + " " + action
            var n := int(clip.frames)
            var columns := int(clip.columns)
            count += 1
            frames += n
            scene._choose(a,k)
            var spr: Sprite2D = scene.specimen
            require(bank.get_frame_count(action)==n,msg+" frame count")
            require(bank.get_animation_loop(action)==clip.loop,msg+" flags")
            require(absf(bank.get_animation_speed(action)*clip.seconds - n)<0.0001,msg+" speed")
            require(spr.centered and spr.offset == Vector2.ZERO,msg+" pivot")
            for i in n:
                var texture: AtlasTexture = bank.get_frame_texture(action,i)
                var origin := Vector2(i%columns,floori(float(i)/columns))*size
                require(texture.region==Rect2(origin,size) and texture.filter_clip,msg+" padding")
                require(Rect2(Vector2.ZERO,texture.atlas.get_size()).encloses(texture.region),msg+" extents")
            for hz in [30,60,90,120,144,165]:
                for step in range(ceili(hz * clip.seconds * 2.1)):
                    var sec: float = float(step)/float(hz)
                    scene.clock = sec
                    scene._sample()
                    var index := floori(spr.region_rect.position.y/size.y)*columns + roundi(spr.region_rect.position.x/size.x)
                    var fraction: float = spr.material.get_shader_parameter("fraction")
                    var expected: float = sec/clip.seconds*n
                    var error := absf(wrapf(index+fraction-expected, -0.5*n,0.5*n))
                    require(error<0.0001,msg+" temporal phase")
                    var offset: Vector2 = spr.material.get_shader_parameter("neighbor")
                    var target: AtlasTexture = bank.get_frame_texture(action,(index+1)%n)
                    require((spr.region_rect.position + offset*spr.texture.get_size()).is_equal_approx(target.region.position) or (spr.region_rect.position + offset*spr.texture.get_size()).distance_to(target.region.position)<.002,msg+" neighbor")
                    checked+=1
            scene.clock = 0
            scene._step(-1)
            require(absf(scene.clock-clip.seconds*(1.0-1.0/n))<.00001,msg+" backstep")
            scene._step(1)
            require(minf(scene.clock,absf(scene.clock-clip.seconds))<.00001,msg+" forward step")
    # Trigger events at phases where resetting the pose would be conspicuous.
    for a in 4:
        scene._choose(a, 5)
        require(scene.sequence, "sequence button")
        for i in 192:
            var t := (i+0.37)/120.0
            scene.specimen.seek_seconds(t)
            var region: Rect2 = scene.specimen.region_rect
            var anchor: Vector2 = scene.specimen.position
            scene.specimen.pose_at(t,0.051,0.127,0.073)
            require(scene.specimen.region_rect==region and scene.specimen.position==anchor, "cell phase reset")
            scene.specimen.pose_at(t,0.18,0.40,0.30)
            require(scene.specimen.material.get_shader_parameter("deformation")==Vector2.ONE,"action recovery")
    print("Checked 768 mid-cycle action starts and recoveries.")
    print("%d actors / %d clips / %d frames / %d seeks at 30, 60, 90, 120, 144 and 165 Hz." % [actors.size(),count,frames,checked])
    if "--capture" in OS.get_cmdline_user_args():
        for pick in [[0,5],[3,0],[12,0]]:
            scene._choose(pick[0],pick[1])
            scene.clock = 0.42
            scene._sample()
            await process_frame
            await RenderingServer.frame_post_draw
            var img := root.get_texture().get_image()
            img.save_png("res://tmp/motion/godot-%d.png" % pick[0])
    print("Motion checks failed" if failed else "Motion checks passed")
    quit(1 if failed else 0)
