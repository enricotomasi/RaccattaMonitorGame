extends Node2D

const Shift = preload("res://shift.gd")
const Art = preload("res://art.gd")
enum State { INTRO, RUN, PAUSE, END, OUT }
const SOUND := Rect2(1014, 8, 130, 62)
const PAUSE := Rect2(936, 8, 72, 62)
const PLAY := Rect2(70, 422, 400, 84)

var state := State.INTRO
var run := Shift.new()
var art := Art.new()
var finger := -1
var target := -1.0
var clock := 0.0
var flash := 0.0
var promotion := 0.0
var rewards: Array[Dictionary] = []
var facing_left := false
var restart_lock := 0.0
var new_best := false
var music_requested := false
var music_pending := false
var full_song: AudioStreamMP3
var outro := 0.0

func _ready() -> void:
	if not $Portal.bridge:
		$Music.stream = load("res://audio/RaccattaMonitorSong.mp3")
	else:
		$Music.finished.connect(_continue_music)

func _continue_music() -> void:
	if state != State.RUN:
		return
	if full_song:
		$Music.stream = full_song
		$Music.play(12.0)
	else:
		$Music.play()

func _request_music() -> void:
	music_requested = true
	music_pending = true
	var request := HTTPRequest.new()
	add_child(request)
	request.timeout = 20
	request.request_completed.connect(func(result, code, _headers, bytes):
		music_pending = false
		request.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			return
		var song := AudioStreamMP3.new()
		song.data = bytes
		song.loop = true
		full_song = song
	)
	if request.request($Portal.bridge.musicURL) != OK:
		music_pending = false
		request.queue_free()

func _start() -> void:
	if state != State.PAUSE:
		run = Shift.new()
		run.result.connect(_result)
		rewards.clear()
		flash = 0
		promotion = 0
		facing_left = false
		music_requested = false
		$Music.stop()
		if full_song:
			$Music.stream = full_song
	state = State.RUN
	$Music.stream_paused = false
	$Portal.playing(true)
	if $Music.stream and not $Music.playing:
		$Music.play()

func _stop(next: State) -> void:
	state = next
	finger = -1
	target = -1
	$Music.stream_paused = true
	$Portal.playing(false)
	new_best = run.score > $Portal.best
	$Portal.record(run.score)
	if next == State.OUT:
		outro = 0.95
		restart_lock = 1.1

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		if state == State.RUN and is_node_ready():
			_stop(State.PAUSE)

func _result(points: int, promoted: bool, at: Vector2, recovered: int, exploded: bool) -> void:
	if points:
		$Catch.pitch_scale = 1.0 + minf(run.streak * 0.03, 0.45)
		$Catch.play()
		if promoted:
			promotion = 1.35
			if run.rank == Shift.RANKS.size() - 1:
				$Portal.celebrate()
	else:
		flash = 0.32
		if exploded:
			$Burst.play()
		else:
			$Miss.play()
	rewards.append({"pos": at, "time": 0.95, "points": points, "recovered": recovered, "dv": exploded})
	if run.lives == 0:
		_stop(State.OUT)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_M:
			$Portal.toggle_sound()
		elif state == State.RUN and e.keycode in [KEY_P, KEY_SPACE]:
			_stop(State.PAUSE)
		elif state != State.RUN and restart_lock <= 0 and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_P]:
			_start()
		elif e.is_action("ui_left") or e.is_action("ui_right"):
			target = -1
	elif e is InputEventMouseMotion and state == State.RUN and finger == -1:
		if e.position.y > 76:
			target = e.position.x
	elif e is InputEventScreenDrag and finger == e.index:
		target = e.position.x
	elif e is InputEventScreenTouch:
		if e.pressed and finger == -1:
			_press(e.position, e.index)
		elif not e.pressed and finger == e.index:
			finger = -1
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		_press(e.position, -1)

func _press(pos: Vector2, index: int) -> void:
	if SOUND.has_point(pos):
		$Portal.toggle_sound()
	elif state == State.RUN:
		if PAUSE.has_point(pos):
			_stop(State.PAUSE)
		else:
			finger = index
			target = pos.x
	elif PLAY.grow(12).has_point(pos) and restart_lock <= 0:
		_start()

func _physics_process(dt: float) -> void:
	clock += dt
	restart_lock -= dt
	if state == State.RUN:
		var axis := Input.get_axis("ui_left", "ui_right")
		if axis:
			target = -1
		run.advance(dt, axis, target)
		if state == State.RUN and not music_requested and not music_pending and not full_song:
			if $Portal.bridge and $Portal.bridge.musicReady and not AudioServer.is_bus_mute(0):
				_request_music()
		if run.x < 185:
			facing_left = true
		elif run.x > 330:
			facing_left = false
	if state == State.OUT:
		outro -= dt
		if outro <= 0:
			state = State.END
	if state in [State.RUN, State.OUT]:
		flash = maxf(0, flash - dt)
		promotion = maxf(0, promotion - dt)
		for reward in rewards.duplicate():
			reward.time -= dt
			if reward.time <= 0:
				rewards.erase(reward)
	queue_redraw()

func _draw() -> void:
	art.render(self)
