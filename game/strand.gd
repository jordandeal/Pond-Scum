extends RefCounted
## Positions are in pond coordinates. The last vertex follows the nucleus.
## Both the preview and the catch come from the same candidate polygon.

const BODY := 68.0
const LIFE := 3.5
const STEP := BODY * 0.25
const GAP := BODY * 0.5
const SHOW_SEAM := BODY * 1.45
const MIN_AREA := 0.5 * BODY * BODY
const EPS := 0.01

var points := PackedVector2Array()
var times := PackedFloat64Array()
var preview := PackedVector2Array()
var stopped := false

func reset(pos: Vector2, now: float) -> void:
    points = PackedVector2Array([pos])
    times = PackedFloat64Array([now])
    preview.clear()
    stopped = true

func _expire(now: float) -> void:
    var cutoff := now - LIFE
    while times.size() > 1 and times[1] <= cutoff:
        times.remove_at(0)
        points.remove_at(0)
    if times.size() > 1 and times[0] < cutoff:
        var u := (cutoff - times[0]) / (times[1] - times[0])
        points[0] = points[0].lerp(points[1], u)
        times[0] = cutoff

func _append(pos: Vector2, stamp: float) -> void:
    points.append(pos)
    times.append(stamp)

func _move_head(dest: Vector2, stamp: float) -> void:
    # Preserve sharp keyboard corners, even when a turn falls between samples.
    var head := points[-1]
    if stopped or points.size() < 2:
        _append(dest, stamp)
    else:
        var incoming := head - points[-2]
        var outgoing := dest - head
        if incoming.length_squared() > EPS and incoming.normalized().dot(outgoing.normalized()) < 0.992:
            _append(dest, stamp)
        else:
            points[-1] = dest
            times[-1] = stamp
    stopped = false
    var length := dest.distance_to(points[-2])
    if length > STEP + EPS:
        var u := STEP / length
        points[-1] = points[-2].lerp(dest, u)
        times[-1] = lerpf(times[-2], stamp, u)
        _append(dest, stamp)

func _candidate(previous: Vector2) -> PackedVector2Array:
    var tip := points[-1]
    var best := PackedVector2Array()
    var limit := SHOW_SEAM * SHOW_SEAM
    var distance := 0.0
    var twice_area := 0.0
    # Walk backwards. A newer reachable crossing wins. The suffix area is
    # accumulated about the tip so it stays precise far from the origin.
    for i in range(points.size() - 2, -1, -1):
        var a := points[i]
        var b := points[i + 1]
        var seg_len := a.distance_to(b)
        if seg_len < EPS:
            continue
        var suffix := twice_area
        twice_area += (a - tip).cross(b - tip)
        distance += seg_len
        if distance < BODY or minf(a.distance_squared_to(tip),b.distance_squared_to(tip)) > (SHOW_SEAM + STEP) ** 2:
            continue
        var q := Geometry2D.get_closest_point_to_segment(tip, a, b)
        if distance - a.distance_to(q) < BODY:
            continue
        var exact = Geometry2D.segment_intersects_segment(previous, tip, a, b)
        if exact != null:
            q = exact
        var d2 := q.distance_squared_to(tip)
        if d2 > limit + EPS:
            continue
        # Only offer a seam when swimming toward the trail. Without this,
        # ordinary right-angle turns can briefly suggest a tiny triangle.
        if d2 > GAP * GAP and (tip - previous).dot(q - tip) <= 0:
            if not stopped or preview.is_empty():
                continue
        var area := absf(suffix + (q - tip).cross(b - tip)) * 0.5
        if area < MIN_AREA:
            continue
        var polygon := PackedVector2Array([q])
        for j in range(i + 1, points.size()):
            if polygon[-1].distance_squared_to(points[j]) > EPS:
                polygon.append(points[j])
        if polygon[-1].distance_squared_to(polygon[0]) < EPS:
            polygon.resize(polygon.size()-1)
        if polygon.size() < 3:
            continue
        if d2 <= GAP * GAP:
            return polygon
        if d2 < limit:
            limit = d2
            best = polygon
    return best

func advance(dest: Vector2, now: float) -> Array[PackedVector2Array]:
    var caught: Array[PackedVector2Array] = []
    if points.is_empty():
        reset(dest, now)
        return caught
    var from := points[-1]
    var start := times[-1]
    if from.distance_squared_to(dest) < 0.000001:
        # Keep the arrival and departure times separate. Standing still must
        # never refresh a long straight section of trail.
        if not stopped:
            _append(dest, now)
        else:
            times[-1] = now
        stopped = true
        _expire(now)
        preview = _candidate(dest) if points.size() > 2 else PackedVector2Array()
        return caught
    # Long steps (especially Burst) still get swept, time-stamped samples.
    var steps := maxi(1, ceili(from.distance_to(dest) / STEP))
    for n in range(1, steps + 1):
        var u := float(n) / steps
        var pos := from.lerp(dest, u)
        var stamp := lerpf(start, now, u)
        var previous := points[-1]
        _move_head(pos, stamp)
        _expire(stamp)
        preview = _candidate(previous)
        if not preview.is_empty() and preview[0].distance_squared_to(pos) <= GAP * GAP + EPS:
            caught.append(preview.duplicate())
            reset(pos, stamp)
    return caught
