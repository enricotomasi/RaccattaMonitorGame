extends SceneTree

func _initialize():
	check.call_deferred()

func check():
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.get_node("Portal").best = 99999
	var player: AudioStreamPlayer = game.get_node("Music")
	var song = player.stream
	player.stream = load("res://audio/intro.mp3")
	player.finished.connect(game._continue_music)
	game._start()
	assert(player.playing and player.stream.get_length() > 11.9)
	game._stop(game.State.PAUSE)
	assert(player.stream_paused)
	game._start()
	assert(not player.stream_paused)
	player.stop()
	game._continue_music()
	assert(player.playing and player.stream != song)
	game.full_song = song
	game._continue_music()
	assert(player.playing and player.stream == song)
	game.run.lives = 1
	game.run.countdown = 2
	game.run.drops.append({"kind":"dv","radius":88,"x":576,"y":475,"speed":166})
	game._physics_process(0.01)
	assert(game.state == game.State.OUT and game.run.lives == 0)
	assert(game.rewards[0].dv and game.get_node("Burst").playing)
	for frame in 75:
		game._physics_process(1.0/60)
	assert(game.state == game.State.END)
	game._start()
	assert(game.run.lives == 5 and game.rewards.is_empty() and player.playing)
	print("Music start, pause, fallback, transition, last DV and restart passed")
	game.queue_free()
	await create_timer(0.35).timeout
	quit()
