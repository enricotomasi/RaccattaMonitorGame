extends SceneTree

const Shift = preload("res://shift.gd")

func resolve(run, kind, hit):
	run.countdown = 2.0
	run.drops.append({"kind":kind,"x":run.x if hit else 68.0,"y":475 if hit else 617,"radius":100,"speed":166})
	run.advance(0.01,0,-1)
	assert(run.drops.is_empty())

func badges():
	var r := Shift.new()
	resolve(r,"normal",false)
	assert(r.lives == 4)
	resolve(r,"green",true)
	assert(r.lives == 5)
	resolve(r,"green",true)
	assert(r.lives == 5)
	resolve(r,"dv",false)
	assert(r.lives == 5 and r.streak == 2 and r.score == 20 and r.rank == 1)
	resolve(r,"dv",true)
	assert(r.lives == 4 and r.streak == 0 and r.score == 20)
	r.score = Shift.GOALS[2] - 10
	resolve(r,"normal",true)
	assert(r.lives == 5 and r.rank == 2)
	r.rank = 5
	r.score = Shift.GOALS[5]
	r.lives = 3
	r.streak = 14
	resolve(r,"normal",true)
	assert(r.lives == 4 and r.streak == 15)
	r.rank = Shift.MICRO - 1
	r.lives = 5
	r.score = 640
	resolve(r,"normal",true)
	assert(r.capacity() == 6 and r.lives == 6)
	resolve(r,"green",true)
	assert(r.lives == 6)
	r.lives = 1
	resolve(r,"dv",true)
	assert(r.lives == 0)
	print("Badge and DV tests passed")

func _initialize():
	assert(Shift.RANKS.size() == 16)
	assert(Shift.RANKS.size() == Shift.GOALS.size() and Shift.RANKS.size() == Shift.GAPS.size() and Shift.RANKS.size() == Shift.FALL.size() and Shift.RANKS.size() == Shift.DISTANCE.size())
	assert(Shift.RANKS[0] == "APPRENDISTA" and Shift.RANKS[1] == "GARZONE" and Shift.RANKS[8] == "1° LIVELLO")
	assert(Shift.RANKS[-3] == "COO" and Shift.RANKS[-2] == "CTO" and Shift.RANKS[-1] == "CEO")
	badges()
	for fps in [30, 60, 120]:
		seed(42)
		var run := Shift.new()
		var ranks := [0]
		var seen := 0
		var previous := 576.0
		var last_arrival := 0.0
		for frame in range(fps * 150):
			var aim := run.x
			if run.drops:
				var front := run.drops[0]
				aim = front.x
				if front.kind == "dv":
					aim += 125 if aim < 576 else -125
					if front.y > 516 and run.drops.size() > 1:
						aim = run.drops[1].x
			run.advance(1.0 / fps, 0, aim)
			if ranks.back() != run.rank:
				ranks.append(run.rank)
			if run.spawned > seen:
				var d := run.drops.back() as Dictionary
				var arrival: float = float(frame)/fps + 442.0/d.speed
				var distance := absf(d.x - previous)
				assert(distance <= (arrival-last_arrival-0.12)*Shift.SPEED)
				if run.rank == 0:
					assert(distance <= 210 and d.speed < 214)
				if run.rank == Shift.MICRO and d.kind != "dv":
					assert(run.last_gap < Shift.GAPS[Shift.MICRO-1] and d.radius == Shift.LIMIT)
				seen = run.spawned
				previous = d.x
				last_arrival = arrival
		assert(ranks == range(Shift.RANKS.size()))
		assert(Shift.RANKS[Shift.MICRO] == "MICROMANAGER" and Shift.RANKS[Shift.MICRO+1] == "FINTO PORTABORSE DEL FINTO CEO" and Shift.RANKS[Shift.MICRO+2] == "FINTO CEO" and Shift.RANKS[Shift.MICRO+3] == "MANAGER")
		print(fps, " fps: ", run.score, " points, ", run.caught, " catches")
		assert(run.lives == 6 and run.rank == Shift.RANKS.size() - 1)
		var fresh := Shift.new()
		assert(fresh.score == 0 and fresh.streak == 0 and fresh.drops.is_empty())
		for frame in range(fps * 60):
			fresh.advance(1.0 / fps, -1, -1)
		assert(fresh.lives == 0 and fresh.streak == 0 and fresh.x >= 68)
	print("Shift tests passed")
	quit()
