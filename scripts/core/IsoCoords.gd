# IsoCoords.gd
# Pure isometric coordinate math. No dependencies -> fully unit-testable.
# Tile is a diamond: width = TILE_W, height = TILE_H.
# Grid (gx, gy) -> world (sx, sy):
#   sx = (gx - gy) * TILE_W / 2
#   sy = (gx + gy) * TILE_H / 2
class_name IsoCoords
extends RefCounted

const TILE_W := 64.0
const TILE_H := 32.0

static func grid_to_world(gx: int, gy: int) -> Vector2:
        return Vector2((gx - gy) * TILE_W * 0.5, (gx + gy) * TILE_H * 0.5)

static func grid_to_worldv(cell: Vector2i) -> Vector2:
        return grid_to_world(cell.x, cell.y)

static func world_to_grid(world: Vector2) -> Vector2i:
        var u: float = world.x / (TILE_W * 0.5) # gx - gy
        var v: float = world.y / (TILE_H * 0.5) # gx + gy
        var gx: float = floor((u + v) * 0.5)
        var gy: float = floor((v - u) * 0.5)
        return Vector2i(int(gx), int(gy))

# Manhattan distance on the grid (matches how units/waves move along axes).
static func grid_distance(a: Vector2i, b: Vector2i) -> int:
        return abs(a.x - b.x) + abs(a.y - b.y)

# Squared grid distance used by turrets for range comparisons.
static func grid_distance_sq(a: Vector2i, b: Vector2i) -> int:
        var dx := a.x - b.x
        var dy := a.y - b.y
        return dx * dx + dy * dy
