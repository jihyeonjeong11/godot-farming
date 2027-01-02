extends RefCounted

enum Kind { ENTRANCE, QUEEN, NURSERY, FUNGUS, GRANARY, CRYSTAL, MIDDEN }

const FACE_HEIGHT := 3
const MIN_ROCK_HEIGHT := FACE_HEIGHT + 1
const MIN_ROCK_WIDTH := 2
const MIN_FLOOR_SPAN := 2
const MARGIN := 6


class Chamber:
	var kind: Kind
	var center: Vector2
	var radius: Vector2
	var parent := -1
	var traffic := 1
	var cells: Array[Vector2i] = []
	var tunnel: PackedVector2Array


var size: Vector2i
var floor_cells: Dictionary[Vector2i, bool] = {}
var nodes: Array[Chamber] = []
var chambers: Array[Chamber] = []
var entrance: Chamber
var queen: Chamber

var _rng := RandomNumberGenerator.new()
var _noise := FastNoiseLite.new()


func generate(map_size: Vector2i, chamber_count: int, nest_seed: int) -> void:
	size = map_size
	_rng.seed = nest_seed
	_noise.seed = nest_seed
	_noise.frequency = 0.09
	_plan_shaft()
	_plan_chambers(chamber_count)
	_count_traffic()
	_dig()
	_open_thin_rock()
	_seal_pockets()
	_assign_kinds()
	_collect_cells()


func path_to_entrance(from: Chamber) -> PackedVector2Array:
	var path := PackedVector2Array()
	var node := from
	while node.parent >= 0:
		for i in range(node.tunnel.size() - 1, -1, -1):
			path.append(node.tunnel[i])
		node = nodes[node.parent]
	return path


func _plan_shaft() -> void:
	entrance = _add_node(Vector2(size.x * 0.5, MARGIN + 7), Vector2(5, 3), -1)
	var bottom := size.y - MARGIN - 6.0
	var steps := roundi((bottom - entrance.center.y) / 9.0)
	var side := 1.0 if _rng.randf() < 0.5 else -1.0
	for i in range(1, steps):
		var y := lerpf(entrance.center.y, bottom, float(i) / steps)
		var x := size.x * 0.5 + side * _rng.randf_range(3.0, size.x * 0.13)
		side = -side
		_add_node(Vector2(x, y), Vector2.ZERO, nodes.size() - 1)
	queen = _add_node(Vector2(size.x * 0.5 + side * _rng.randf_range(4.0, 10.0), bottom), Vector2(9, 5), nodes.size() - 1)


func _plan_chambers(count: int) -> void:
	var tries := 0
	var planned: Array[Chamber] = []
	while planned.size() < count and tries < 4000:
		tries += 1
		var chamber := Chamber.new()
		chamber.radius = Vector2(_rng.randf_range(4.0, 7.0), _rng.randf_range(2.6, 4.0))
		chamber.center = Vector2(
			_rng.randf_range(MARGIN + chamber.radius.x, size.x - MARGIN - chamber.radius.x),
			_rng.randf_range(entrance.center.y + 5.0, size.y - MARGIN - chamber.radius.y))
		if _has_room(chamber, planned):
			planned.append(chamber)
	planned.sort_custom(func(a: Chamber, b: Chamber) -> bool:
		return absf(a.center.x - size.x * 0.5) < absf(b.center.x - size.x * 0.5))
	for chamber in planned:
		chamber.parent = _closest_node(chamber.center)
		nodes.append(chamber)
		chambers.append(chamber)


func _has_room(chamber: Chamber, planned: Array[Chamber]) -> bool:
	for other: Chamber in nodes + planned:
		var gap := (chamber.center - other.center).abs() - chamber.radius - other.radius
		if gap.x < 3.0 and gap.y < MIN_ROCK_HEIGHT + 2.0:
			return false
	return true


func _closest_node(point: Vector2) -> int:
	var best := 0
	var best_cost := INF
	for i in nodes.size():
		if nodes[i] == queen:
			continue
		var delta := point - nodes[i].center
		var climb := maxf(-delta.y, 0.0)
		var cost := delta.length() + climb * 1.5
		if cost < best_cost:
			best_cost = cost
			best = i
	return best


func _count_traffic() -> void:
	for node in nodes:
		var up := node.parent
		while up >= 0:
			nodes[up].traffic += 1
			up = nodes[up].parent


func _dig() -> void:
	for node in nodes:
		if node.radius != Vector2.ZERO:
			_dig_chamber(node)
		if node.parent >= 0:
			node.tunnel = _bend(nodes[node.parent].center, node.center)
			_dig_tunnel(node.tunnel, 1.3 + 0.28 * sqrt(node.traffic))


func _dig_chamber(chamber: Chamber) -> void:
	var reach := Vector2i((chamber.radius * 1.4).ceil())
	var middle := Vector2i(chamber.center)
	for y in range(-reach.y, reach.y + 1):
		for x in range(-reach.x, reach.x + 1):
			var cell := middle + Vector2i(x, y)
			var wobble := 1.0 + _noise.get_noise_2d(cell.x * 2.0, cell.y * 2.0) * 0.55
			if (Vector2(x, y) / chamber.radius).length() <= wobble:
				_dig_cell(cell)


func _bend(from: Vector2, to: Vector2) -> PackedVector2Array:
	var along := to - from
	var control := from + along * 0.5 + along.orthogonal() * _rng.randf_range(-0.28, 0.28)
	var steps := maxi(ceili(along.length() * 1.5), 2)
	var points := PackedVector2Array()
	for i in steps + 1:
		var t := float(i) / steps
		var point := from.lerp(control, t).lerp(control.lerp(to, t), t)
		var sway := _noise.get_noise_2d(point.x * 3.0 + 500.0, point.y * 3.0) * 2.5 * sin(t * PI)
		points.append(point + along.orthogonal().normalized() * sway)
	return points


func _dig_tunnel(points: PackedVector2Array, radius: float) -> void:
	for point in points:
		var reach := ceili(radius)
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				var cell := Vector2i(point.floor()) + Vector2i(x, y)
				if (Vector2(cell) + Vector2(0.5, 0.5)).distance_to(point) <= radius:
					_dig_cell(cell)


func _dig_cell(cell: Vector2i) -> void:
	if Rect2i(Vector2i.ZERO, size).grow(-MARGIN + 1).has_point(cell):
		floor_cells[cell] = true


func _open_thin_rock() -> void:
	var changed := true
	while changed:
		var columns := _open_runs(Vector2i.DOWN, MIN_ROCK_HEIGHT)
		var rows := _open_runs(Vector2i.RIGHT, MIN_ROCK_WIDTH)
		changed = columns or rows


func _open_runs(step: Vector2i, min_rock: int) -> bool:
	var before := floor_cells.size()
	for cell: Vector2i in floor_cells.keys():
		if floor_cells.has(cell + step):
			continue
		for distance in range(2, min_rock + 1):
			if floor_cells.has(cell + step * distance):
				for i in range(1, distance):
					floor_cells[cell + step * i] = true
				break
		if not floor_cells.has(cell + step) and not floor_cells.has(cell - step):
			for i in range(1, MIN_FLOOR_SPAN):
				_dig_cell(cell + step * i)
	return floor_cells.size() != before


func _seal_pockets() -> void:
	var start := Vector2i(entrance.center)
	var reached: Dictionary[Vector2i, bool] = {start: true}
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_back()
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if floor_cells.has(cell + step) and not reached.has(cell + step):
				reached[cell + step] = true
				frontier.append(cell + step)
	floor_cells = reached


func _assign_kinds() -> void:
	entrance.kind = Kind.ENTRANCE
	queen.kind = Kind.QUEEN
	var rest := chambers.duplicate()
	var take := func(kind: Kind, amount: int, score: Callable) -> void:
		rest.sort_custom(func(a: Chamber, b: Chamber) -> bool: return score.call(a) < score.call(b))
		for i in mini(amount, rest.size()):
			rest.pop_front().kind = kind
	take.call(Kind.NURSERY, 3, func(c: Chamber) -> float: return c.center.distance_to(queen.center))
	take.call(Kind.MIDDEN, 2, func(c: Chamber) -> float: return c.center.y - absf(c.center.x - size.x * 0.5) + c.traffic * 20.0)
	take.call(Kind.CRYSTAL, 1, func(c: Chamber) -> float: return c.traffic * 20.0 - c.center.y)
	take.call(Kind.GRANARY, ceili(rest.size() * 0.5), func(c: Chamber) -> float: return c.center.y)
	take.call(Kind.FUNGUS, rest.size(), func(c: Chamber) -> float: return c.center.y)
	chambers.push_front(entrance)
	chambers.append(queen)


func _collect_cells() -> void:
	for cell: Vector2i in floor_cells:
		for chamber in chambers:
			if ((Vector2(cell) + Vector2(0.5, 0.5) - chamber.center) / chamber.radius).length() <= 1.0:
				chamber.cells.append(cell)
				break


func _add_node(center: Vector2, radius: Vector2, parent: int) -> Chamber:
	var node := Chamber.new()
	node.center = center
	node.radius = radius
	node.parent = parent
	nodes.append(node)
	return node
