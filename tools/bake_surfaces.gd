extends SceneTree
## Original linear, periodic surface data (not a color image).
## R broad mottling (neutral .50), G pitting (neutral .50),
## B aggregate (neutral .23), A inverse fractures (1 = no fracture).
## Godot 4.5.1: godot --headless --path . --script res://tools/bake_surfaces.gd
const SIZE := 512
const OUTPUT := "res://assets/surface_masks.png"

func random_value(x: int, y: int, salt: int) -> float:
	var key := (x * 83492791) ^ (y * 297657976) ^ (salt * 7314857)
	key = (key ^ (key >> 16)) * 0x45d9f3b
	return float((key ^ (key >> 16)) & 0xffffff) / 16777215.0

func periodic_value(uv: Vector2, cells: int, salt: int) -> float:
	var sample := uv * cells
	var cell := Vector2i(sample.floor())
	var f := sample - Vector2(cell)
	# Quintic fade: no change in the first two derivatives at lattice boundaries.
	f = f * f * f * (f * (f * 6.0 - Vector2(15.0, 15.0)) + Vector2(10.0, 10.0))
	var x := posmod(cell.x, cells)
	var y := posmod(cell.y, cells)
	var xx := (x + 1) % cells
	var yy := (y + 1) % cells
	return lerpf(lerpf(random_value(x, y, salt), random_value(xx, y, salt), f.x),
		lerpf(random_value(x, yy, salt), random_value(xx, yy, salt), f.x), f.y)

func grain(uv: Vector2, cells: int, salt: int, coverage: float) -> float:
	var sample := uv * cells
	var cell := Vector2i(sample.floor())
	var x := posmod(cell.x, cells)
	var y := posmod(cell.y, cells)
	var strength := random_value(x, y, salt)
	if strength < 1.0 - coverage:
		return 0.0
	var center := Vector2(0.5, 0.5)
	center += (Vector2(random_value(x, y, salt + 1), random_value(x, y, salt + 4)) -
		Vector2(0.5, 0.5)) * 0.30
	var r := sample - Vector2(cell) - center
	r.y += r.x * (random_value(x, y, salt + 6) - 0.5) * 0.48
	var radius := lerpf(0.15, 0.33, random_value(x, y, salt + 3))
	# All features fall to zero before their cell edge; low-pass shoulders
	# survive filtered near shots without producing one-pixel salt and pepper.
	return (1.0 - smoothstep(radius * 0.36, radius,
		(r * Vector2(1.12, 1.24)).length())) * lerpf(0.57, 1.0, strength)

func fracture(uv: Vector2, width_noise: float, breakup: float) -> float:
	const CELLS := 7
	var warp := Vector2(periodic_value(uv, 13, 20), periodic_value(uv, 13, 27))
	var sample := uv * CELLS + (warp - Vector2(0.5, 0.5)) * 0.31
	var cell := Vector2i(sample.floor())
	var first := 1.0e6
	var second := 1.0e6
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	for iy in range(-1, 2):
		for ix in range(-1, 2):
			var candidate := cell + Vector2i(ix, iy)
			var x := posmod(candidate.x, CELLS)
			var y := posmod(candidate.y, CELLS)
			var site := Vector2(candidate) + Vector2(0.5, 0.5)
			site += (Vector2(random_value(x, y, 30), random_value(x, y, 32)) -
				Vector2(0.5, 0.5)) * 0.84
			var distance_sq := sample.distance_squared_to(site)
			if distance_sq < first:
				second = first
				b = a
				first = distance_sq
				a = site
			elif distance_sq < second:
				second = distance_sq
				b = site
	# Distances to bisectors give lines a more consistent width than the raw
	# nearest-neighbor distance ratio. A patch mask tapers the lines to nothing.
	var edge := (second - first) * 0.5 / maxf(a.distance_to(b), 0.001)
	var width := lerpf(0.008, 0.021, width_noise)
	var strength := 0.84 * smoothstep(0.40, 0.64, breakup)
	return strength * (1.0 - smoothstep(width * 0.27, width, edge))

func _initialize() -> void:
	var tile := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	for y in SIZE:
		for x in SIZE:
			# Texel centers on a torus. Opposite edges are neighbors, not duplicated.
			var uv := Vector2(x + 288.5, y + 279.5) / SIZE
			var broad := periodic_value(uv, 6, 2)
			var medium := periodic_value(uv, 17, 8)
			var small := periodic_value(uv, 39, 19)
			var red := 0.519 + 0.36 * (broad - 0.5) + 0.17 * (medium - 0.5) + 0.06 * (small - 0.5)
			var deep_pore := grain(uv, 68, 42, 0.46)
			var shallow_pore := grain(uv, 113, 53, 0.59)
			var green := 0.51 + 0.14 * (medium - 0.5) + 0.19 * (small - 0.5)
			green -= 0.26 * deep_pore + 0.118 * shallow_pore
			var stone := grain(uv, 116, 75, 0.71)
			var blue := 0.216 + 0.14 * (small - 0.5) + 0.072 * (medium - 0.5)
			blue += stone * lerpf(0.31, 0.61, small)
			var alpha := 1.0 - fracture(uv, small, broad * 0.15 + medium * 0.42 + small * 0.43)
			tile.set_pixel(x, y, Color(red, green, blue, alpha))
	var result := tile.save_png(OUTPUT)
	print("Surface masks generated ", SIZE, " x ", SIZE, " / ", error_string(result))
	quit(result)
