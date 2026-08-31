extends "res://tests/TestBase.gd"

func test_origin_round_trip() -> void:
	for c in [Vector2i(0,0), Vector2i(3,5), Vector2i(-2,7), Vector2i(10,-4), Vector2i(12,12)]:
		var w := IsoCoords.grid_to_worldv(c)
		var back := IsoCoords.world_to_grid(w)
		eq(back, c, "round trip %s" % str(c))

func test_known_world_value() -> void:
	# (gx-gy)*W/2 , (gx+gy)*H/2  with W=64,H=32
	var w := IsoCoords.grid_to_world(2, 0)
	eq(w, Vector2(64.0, 32.0), "grid(2,0)->world")
	var w2 := IsoCoords.grid_to_world(0, 2)
	eq(w2, Vector2(-64.0, 32.0), "grid(0,2)->world")
	var w3 := IsoCoords.grid_to_world(1, 1)
	eq(w3, Vector2(0.0, 32.0), "grid(1,1)->world")

func test_world_to_grid_center() -> void:
	# A point at the center of tile (3,5) maps back to (3,5).
	var center := IsoCoords.grid_to_world(3, 5)
	eq(IsoCoords.world_to_grid(center), Vector2i(3, 5), "center of (3,5)")

func test_world_to_grid_offcenter() -> void:
	# Just inside the diamond of tile (0,0) should stay (0,0).
	eq(IsoCoords.world_to_grid(Vector2(2, 2)), Vector2i(0, 0), "near origin -> (0,0)")
	# Far enough right flips into (1,-1) territory is not the point; we just
	# assert monotonic behaviour along +x.
	var a := IsoCoords.world_to_grid(Vector2(40, 20))
	var b := IsoCoords.world_to_grid(Vector2(80, 40))
	gte(b.x, a.x, "increasing x moves gx up")

func test_grid_distance() -> void:
	eq(IsoCoords.grid_distance(Vector2i(0,0), Vector2i(3,4)), 7, "manhattan 3,4")
	eq(IsoCoords.grid_distance(Vector2i(2,2), Vector2i(2,2)), 0, "same cell")
	eq(IsoCoords.grid_distance(Vector2i(-1,-1), Vector2i(1,1)), 4, "negatives")

func test_grid_distance_sq() -> void:
	eq(IsoCoords.grid_distance_sq(Vector2i(0,0), Vector2i(3,4)), 25, "3^2+4^2")
