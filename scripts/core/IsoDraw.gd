# IsoDraw.gd
# Draws 2.5D isometric primitives (ground tiles + 3D-looking boxes) using only
# 2D polygons. This is what gives the game its 2.5D look without any 3D scene.
#
# Diamond tile corners (screen space, relative to footprint center):
#   N (far)   = (0,        -TILE_H/2)
#   E (right) = (TILE_W/2,  0)
#   S (near)  = (0,         TILE_H/2)
#   W (left)  = (-TILE_W/2, 0)
#
# A "box" of height h lifts the top diamond up by h (screen-y -= h).
# Visible side faces (camera looks toward +y): SW (left, darker) and SE (right).
class_name IsoDraw
extends RefCounted

const TILE_W := IsoCoords.TILE_W
const TILE_H := IsoCoords.TILE_H

static func diamond_corners(origin: Vector2 = Vector2.ZERO) -> PackedVector2Array:
	return PackedVector2Array([
		origin + Vector2(0, -TILE_H * 0.5),         # N
		origin + Vector2(TILE_W * 0.5, 0.0),        # E
		origin + Vector2(0.0, TILE_H * 0.5),        # S
		origin + Vector2(-TILE_W * 0.5, 0.0),       # W
	])

# Flat ground diamond with a subtle outline.
static func draw_ground_tile(item: CanvasItem, color: Color, origin: Vector2 = Vector2.ZERO) -> void:
	var c := diamond_corners(origin)
	item.draw_colored_polygon(c, color)
	item.draw_polyline(PackedVector2Array([c[0], c[1], c[2], c[3], c[0]]),
			Color(0.0, 0.0, 0.0, 0.18), 1.0)

# 3D-looking box. top_color is the lit top face; left/right are the shaded sides.
static func draw_box(item: CanvasItem, height: float,
		top_color: Color, left_color: Color, right_color: Color,
		origin: Vector2 = Vector2.ZERO) -> void:
	if height <= 0.0:
		draw_ground_tile(item, top_color, origin)
		return
	var b := diamond_corners(origin)
	var t := PackedVector2Array()
	for i in b.size():
		t.append(b[i] + Vector2(0.0, -height))
	# Draw back-to-front: left side, right side, top.
	# SW (left) face: W(b3), S(b2), tS(t2), tW(t3)
	item.draw_colored_polygon(PackedVector2Array([b[3], b[2], t[2], t[3]]), left_color)
	# SE (right) face: E(b1), S(b2), tS(t2), tE(t1)
	item.draw_colored_polygon(PackedVector2Array([b[1], b[2], t[2], t[1]]), right_color)
	# Top face: N, E, S, W
	item.draw_colored_polygon(PackedVector2Array([t[0], t[1], t[2], t[3]]), top_color)
	# Crisp top outline.
	item.draw_polyline(PackedVector2Array([t[0], t[1], t[2], t[3], t[0]]),
			Color(0.0, 0.0, 0.0, 0.35), 1.2)

# A small health bar above a box (screen-space, caller already offset).
static func draw_health_bar(item: CanvasItem, origin: Vector2, height: float,
		ratio: float, bar_w: float = 40.0, bar_h: float = 5.0) -> void:
	ratio = clamp(ratio, 0.0, 1.0)
	var top := origin + Vector2(0.0, -height - 14.0)
	var bg := Rect2(top - Vector2(bar_w * 0.5, 0.0), Vector2(bar_w, bar_h))
	item.draw_rect(bg, Color(0.0, 0.0, 0.0, 0.6), true)
	var fg := Rect2(bg.position, Vector2(bar_w * ratio, bar_h))
	var col := Color(0.3, 0.85, 0.35) if ratio > 0.5 else (Color(0.95, 0.8, 0.2) if ratio > 0.25 else Color(0.9, 0.25, 0.25))
	item.draw_rect(fg, col, true)
	item.draw_rect(bg, Color(0.0, 0.0, 0.0, 0.8), false, 1.0)
