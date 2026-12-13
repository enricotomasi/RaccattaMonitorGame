extends SceneTree

const Art = preload("res://art.gd")
const Shift = preload("res://shift.gd")
class CoverArt extends Art:
	func box(x, y, w, h, color, radius = 12):
		super.box(x, y, w, h, color, radius)
		boxes[[color,radius]].anti_aliasing_size = 0.3

var art = CoverArt.new()
var canvas := Node2D.new()
var viewport := SubViewport.new()
var output := ProjectSettings.globalize_path("res://../Media/")
var frames := ProjectSettings.globalize_path("res://../tools451/frames/")
var game
var size_px: Vector2i
var camera_x := 576.0

func _initialize():
	generate.call_deferred()

func generate():
	DirAccess.make_dir_recursive_absolute(output)
	DirAccess.make_dir_recursive_absolute(frames)
	root.add_child(viewport)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.add_child(canvas)
	canvas.draw.connect(cover)
	var covers := [Vector2i(1920,1080),Vector2i(800,1200),Vector2i(800,800)]
	if "--video-only" in OS.get_cmdline_user_args():
		covers.clear()
	for resolution in covers:
		size_px = resolution
		viewport.size = resolution
		canvas.queue_redraw()
		await RenderingServer.frame_post_draw
		var img = viewport.get_texture().get_image()
		img.save_png(output + "cover-%dx%d.png" % [resolution.x,resolution.y])
		img.resize(resolution.x/4,resolution.y/4,Image.INTERPOLATE_LANCZOS)
		img.save_png(frames+"check%d.png" % resolution.y)
	canvas.queue_free()
	viewport.size = Vector2i(1152,648)
	seed(176)
	game = load("res://game.tscn").instantiate()
	viewport.add_child(game)
	game.set_physics_process(false)
	await RenderingServer.frame_post_draw
	viewport.get_texture().get_image().save_png(frames+"menu.png")
	game._start()
	game.run.result.disconnect(game._result)
	for i in 2040:
		var run = game.run
		var aim = run.x if run.drops.is_empty() else run.drops[0].x
		if run.drops and run.drops[0].kind == "dv":
			aim += 145 if aim < 576 else -145
		run.advance(1.0/60,0,aim)
	game.run.result.connect(game._result)
	var burst_seen := false
	var danger_seen := false
	for i in 450:
		var run = game.run
		game.target = run.x if run.drops.is_empty() else run.drops[0].x
		if burst_seen and run.drops and run.drops[0].kind == "dv":
			game.target += 145 if game.target < 576 else -145
		game._physics_process(1.0/60)
		game._physics_process(1.0/60)
		await RenderingServer.frame_post_draw
		var img = viewport.get_texture().get_image()
		if not danger_seen and run.drops and run.drops[0].kind == "dv" and run.drops[0].y > 325:
			img.save_png(frames+"danger.png")
			danger_seen = true
		if not burst_seen and game.flash > 0 and game.flash < 0.18:
			img.save_png(frames+"burst.png")
			burst_seen = true
		img.save_jpg(frames + "wide%04d.jpg" % i,0.96)
		camera_x = clampf(lerpf(camera_x,run.x,0.17),190,962)
		var portrait = img.get_region(Rect2i(roundi(camera_x)-190,78,380,570))
		portrait.save_jpg(frames + "tall%04d.jpg" % i,0.98)
	print("Media ready: ", game.run.score)
	viewport.queue_free()
	await create_timer(0.35).timeout
	quit()

func cover():
	var w := size_px.x
	var h := size_px.y
	var wide := w > h
	var tall := h > w
	var side := 1150 if wide else (830 if tall else 635)
	var bg := maxf(w,1.5*h)
	canvas.draw_texture_rect(Art.TOWER,Rect2((w-bg)/2,0,bg,bg/1.5),false)
	canvas.draw_rect(Rect2(0,0,w,h),Color("0c204344"))
	var left := 755 if wide else (-85 if tall else -40)
	var top := h-side+18
	var focus := Vector2(left+side*0.52,top+side*0.74)
	for i in 16:
		var angle := TAU*i/16.0
		canvas.draw_colored_polygon(PackedVector2Array([focus,focus+Vector2.from_angle(angle)*2300,focus+Vector2.from_angle(angle+0.115)*2300]),Color("ffef9829"))
	canvas.draw_texture_rect(Art.HERO,Rect2(left,top,side,side),false)
	art.c = canvas
	var title_size := 140 if wide else 100
	var baseline := 471 if wide else 116
	var width := 944 if wide else w
	for i in 2:
		var title := "RACCATTA" if i == 0 else "MONITOR"
		var pos := Vector2(0,baseline+i*(title_size+4))
		canvas.draw_string_outline(Art.DISPLAY,pos+Vector2(0,9),title,HORIZONTAL_ALIGNMENT_CENTER,width,title_size,20,Art.INK)
		canvas.draw_string_outline(Art.DISPLAY,pos,title,HORIZONTAL_ALIGNMENT_CENTER,width,title_size,14,Art.INK)
		art.label(title,0,pos.y,title_size,Color.WHITE if i==0 else Art.GOLD,width,Art.DISPLAY)
	if wide:
		art.monitor(Vector2(1550,222),4.8,0.23,false)
		art.monitor(Vector2(1190,117),2.3,-0.23,true)
		art.monitor(Vector2(339,865),3.7,-0.26,true)
	elif tall:
		art.monitor(Vector2(567,492),3.4,0.26,false)
		art.monitor(Vector2(211,356),2.3,-0.21,true)
	else:
		art.monitor(Vector2(624,340),2.4,0.2,false)
		art.monitor(Vector2(96,294),1.45,-0.3,true)
	art.c = null
