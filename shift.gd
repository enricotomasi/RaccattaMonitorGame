extends RefCounted

const RANKS := ["INTERN", "ASSISTANT", "SPECIALIST", "TEAM LEAD", "MICROMANAGER", "MANAGER", "DIRECTOR", "VP", "CTO", "CEO"]
const GOALS := [0, 60, 180, 400, 650, 1550, 2150, 2900, 3800, 5000]
const MICRO := 4
const GAPS := [1.65, 1.48, 1.32, 1.16, 0.85, 0.78, 0.72, 0.66, 0.61, 0.56]
const FALL := [166, 185, 210, 240, 325, 360, 390, 425, 460, 495]
const DISTANCE := [210, 280, 350, 425, 530, 520, 480, 440, 400, 370]
const SPEED := 840.0
const RIM := 502.0
const LIMIT := 100.0

var x := 576.0
var lives := 5
var score := 0
var rank := 0
var streak := 0
var caught := 0
var drops: Array[Dictionary] = []
var previous := 576.0
var countdown := 0.0
var spawned := 0
var fall_speed := 166.0
var last_gap := 0.0
var last_dv := false
var next_dv := 7
var next_green := 10

signal result(points: int, promoted: bool, at: Vector2, recovered: int, exploded: bool)

func capacity() -> int:
	return 6 if rank >= MICRO else 5

func advance(dt: float, direction: float, target: float) -> void:
	if lives == 0:
		return
	if target >= 0:
		x = move_toward(x, target, SPEED * dt)
	else:
		x += direction * SPEED * dt
	x = clampf(x, 68, 1084)
	countdown -= dt
	if countdown <= 0:
		_spawn()
	for drop in drops.duplicate():
		drop.y += drop.speed * dt
		if drop.y < RIM - 26:
			continue
		var success: bool = absf(x - drop.x) <= drop.radius and drop.y <= RIM + 14
		if not success and drop.y < 618:
			continue
		drops.erase(drop)
		var dv: bool = drop.kind == "dv"
		if dv and not success:
			continue
		var points := 0
		var before := rank
		var old_lives := lives
		if success and not dv:
			streak += 1
			caught += 1
			points = 10 * mini(5, 1 + floori(streak / 5.0))
			if drop.kind == "gold":
				points *= 2
			score += points
			if rank + 1 < GOALS.size() and score >= GOALS[rank + 1]:
				rank += 1
			var earned := int(drop.kind == "green") + int(streak % 15 == 0) + int(rank != before)
			lives = mini(capacity(), lives + earned)
		else:
			lives -= 1
			streak = 0
		result.emit(points, rank != before, Vector2(drop.x, drop.y), maxi(0, lives-old_lives), dv)
		if lives == 0:
			break

func _spawn() -> void:
	# Ease into promotions. Subtract the shorter flight from available travel time.
	var old_speed := fall_speed
	fall_speed = move_toward(fall_speed, FALL[rank], 16.0)
	var arrival_gap := last_gap + (RIM - 26 - 34) * (1.0 / fall_speed - 1.0 / old_speed)
	var reach := minf(DISTANCE[rank], SPEED * (arrival_gap - 0.18))
	var kind := "normal"
	var number := spawned + 1
	if number % 8 == 0:
		kind = "gold"
	elif number >= next_dv:
		kind = "dv"
		next_dv = number + (randi_range(5, 8) if rank >= MICRO else randi_range(8, 11))
	elif number >= next_green:
		kind = "green"
		next_green = number + (randi_range(24, 30) if rank >= MICRO else randi_range(12, 16))
	# Leave room to dodge the DV and return to the next safe screen.
	if kind == "dv":
		reach = minf(reach, 75.0)
	elif last_dv:
		reach = minf(reach, 150.0)
	if spawned > 0:
		previous = randf_range(maxf(68, previous - reach), minf(1084, previous + reach))
		if spawned == 1:
			previous = 736.0
		elif spawned == 2:
			previous = 550.0
	spawned += 1
	last_dv = kind == "dv"
	var radius := LIMIT + maxf(0, MICRO - rank) * 4
	drops.append({"x": previous, "y": 34.0, "speed": fall_speed, "radius": 88.0 if last_dv else radius, "kind": kind})
	last_gap = GAPS[rank] + (0.18 if last_dv else 0.0)
	countdown += last_gap
