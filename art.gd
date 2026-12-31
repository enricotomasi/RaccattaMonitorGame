extends RefCounted

const TOWER = preload("res://sprites/TT.png")
const HERO = preload("res://sprites/sanpresenzio.png")
const DISPLAY = preload("res://fonts/Azonix.otf")
const INK := Color("0d1832")
const GOLD := Color("ffce45")
const ICE := Color("70f5e1")
const PALE := Color("d2e3fa")
const RED := Color("ff687b")
const GREEN := Color("83ff85")
const BLUE := Color("1147db")
var c: Node2D
var boxes := {}

func box(x, y, w, h, color, radius = 12):
	var key = [color, radius]
	if not boxes.has(key):
		var style := StyleBoxFlat.new()
		style.anti_aliasing_size = 0.6
		style.bg_color = color
		style.set_corner_radius_all(radius)
		boxes[key] = style
	c.draw_style_box(boxes[key], Rect2(x,y,w,h))

func label(s, x, y, size, color = Color.WHITE, width = 0, font = null):
	if not font:
		font = ThemeDB.fallback_font
	var align := HORIZONTAL_ALIGNMENT_CENTER if width else HORIZONTAL_ALIGNMENT_LEFT
	c.draw_string(font, Vector2(x,y), str(s), align, width if width else -1, size, color)

func fitted_label(s, x, y, size, color, max_width, centered = false):
	var font := ThemeDB.fallback_font
	var fit := int(size)
	while fit > 12 and font.get_string_size(str(s), HORIZONTAL_ALIGNMENT_LEFT, -1, fit).x > max_width:
		fit -= 1
	label(s, x, y, fit, color, max_width if centered else 0, font)

func monitor(pos, scale, angle, gold, kind = "normal", time = 0.0):
	c.draw_set_transform(pos, angle, Vector2.ONE * scale)
	var glow := GOLD if gold else ICE
	if kind == "green":
		glow = GREEN
	elif kind == "dv":
		glow = RED
		c.draw_arc(Vector2(19,-31),19,PI,TAU,20,INK,7,true)
		c.draw_arc(Vector2(19,-31),19,PI,TAU,20,GOLD,3,true)
		var spark := Vector2(38,-31)
		for i in 8:
			c.draw_line(spark, spark+Vector2.from_angle(i*TAU/8+time*3)*(13+3*sin(time*12)),GOLD,4,true)
		c.draw_circle(spark,6,Color.WHITE)
	box(-9, 18, 18, 17, INK, 3)
	box(-23, 30, 46, 7, INK, 3)
	box(-43, -33, 86, 61, INK, 9)
	box(-40, -30, 80, 55, glow, 7)
	box(-35, -25, 70, 43, INK, 4)
	if kind == "dv":
		box(-35,-25,70,43,BLUE,4)
		label("DV",-35,7,26,Color.WHITE,70,DISPLAY)
	elif kind == "green":
		box(-35,-25,70,43,Color("006334"),4)
		box(-5,-20,10,32,GREEN,2)
		box(-16,-9,32,10,GREEN,2)
	else:
		for x in [-16, 10]:
			box(x, -16, 6, 12, glow, 3)
		c.draw_arc(Vector2(0,-6), 15, 0.6, PI - 0.6, 16, glow, 3, true)
	c.draw_set_transform(Vector2.ZERO)

func badge(x, active, sixth):
	var paper := Color.WHITE if active else Color("374667")
	var stripe := GOLD if sixth else ICE
	box(x,17,37,46,paper,5)
	box(x,17,37,10,stripe if active else Color("526382"),4)
	box(x+14,11,9,12,Color("8597b4"),2)
	c.draw_circle(Vector2(x+11,38),5,INK,true,-1,true)
	box(x+4,45,14,9,INK,4)
	for y in [36,43,50]:
		box(x+21,y,12,3,INK,1)
	if not active:
		c.draw_line(Vector2(x+2,61),Vector2(x+35,20),RED,3,true)

func burst(pos: Vector2, age: float):
	var t := clampf(age/0.55,0,1)
	var ring := 18 + t * 102
	c.draw_arc(pos,ring,0,TAU,40,Color(GOLD,1-t),7,true)
	c.draw_circle(pos,62*(1-t),Color("ff6c21"),true,-1,true)
	c.draw_circle(pos,38*(1-t),Color.WHITE,true,-1,true)
	for i in 16:
		var axis := Vector2.from_angle(i*TAU/16)
		var p := pos + axis*ring*(1.15 if i%2 else 0.8)
		c.draw_line(p,p+axis*(1-t)*30,GOLD if i%2 else RED,6,true)

func render(game):
	c = game
	c.draw_texture_rect(TOWER, Rect2(0,-93,1152,768), false)
	if game.state in [game.State.RUN, game.State.OUT]:
		field(game)
	else:
		menu(game)
	var portal = game.get_node("Portal")
	box(1014,8,130,62,INK)
	label("Muto" if portal.muted or portal.forced_mute else "Audio sì",1014,47,23,PALE,130)
	c = null

func menu(g):
	var run = g.run
	var portal = g.get_node("Portal")
	c.draw_rect(Rect2(0,0,1152,648), Color("10244944"))
	c.draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(732,0),Vector2(598,648),Vector2(0,648)]),Color("0c1935f7"))
	c.draw_line(Vector2(732,0),Vector2(598,648),GOLD,6,true)
	var bob := sin(g.clock * 2.4) * 9.0
	c.draw_texture_rect(HERO,Rect2(582,53+bob*0.25,608,608),false)
	monitor(Vector2(1007,164+bob),1.68,0.16,false)
	monitor(Vector2(836,84-bob),0.94,-0.23,true)
	var action := "GIOCA"
	if g.state == g.State.INTRO:
		label("RACCATTA",67,98,72,Color.WHITE,0,DISPLAY)
		label("MONITOR",67,174,79,GOLD,0,DISPLAY)
		label("Raccatta i monitor e diventa CEO!",70,220,23)
		monitor(Vector2(104,265),0.72,0,false,"green")
		fitted_label("I monitor verdi restituiscono un badge.",154,263,22,GREEN,435)
		fitted_label("Anche promozioni e 15 prese consecutive.",154,289,20,PALE,435)
		monitor(Vector2(104,337),0.76,0,false,"dv",g.clock)
		label("Schiva i monitor blu DV!",154,330,25,RED)
		label("Monitor DV o mancato: -1 badge",154,360,21,PALE)
		label("Senza badge? Sei licenziato!",70,398,21,GOLD)
	else:
		var paused = g.state == g.State.PAUSE
		action = "RIPRENDI" if paused else "RIGIOCA"
		fitted_label("TURNO IN PAUSA" if paused else "SEI LICENZIATO!",70,140,51,GOLD,535)
		label("%d punti" % run.score,70,226,54)
		fitted_label(run.RANKS[run.rank],72,284,30,ICE,535)
		label("%d monitor raccolti" % run.caught,72,314,22,PALE)
		fitted_label("Da Micromanager hai fino a 6 badge." if paused else "Schiva DV. Raccatta i verdi per un badge.",72,359,25,PALE,535)
	var hover = g.PLAY.has_point(c.get_local_mouse_position())
	box(70,429,400,84,Color("c67822"),20)
	box(70,422,400,84,Color("ffe482") if hover else GOLD,20)
	label(action,70,476,32,INK,400,DISPLAY)
	fitted_label("NUOVO RECORD" if g.state == g.State.END and g.new_best else "RECORD",479,452,19,ICE,124,true)
	label(portal.best,479,489,29,Color.WHITE,124)
	label("Muoviti con A / D, frecce, mouse o touch",72,573,24)
	label("Spazio: gioca o pausa     •     M: audio",72,611,21,PALE)
	box(990,610,154,32,INK,7)
	label("v" + str(ProjectSettings.get_setting("application/config/version")),990,633,19,PALE,154)

func field(g):
	var run = g.run
	c.draw_rect(Rect2(0,0,1152,648),Color("0b245530"))
	c.draw_set_transform(Vector2(run.x,502),0,Vector2(-1 if g.facing_left else 1,1))
	c.draw_texture_rect(HERO,Rect2(-179,-96,250,250),false)
	c.draw_set_transform(Vector2.ZERO)
	for d in run.drops:
		var tint := GOLD if d.kind == "gold" else ICE
		if d.kind == "dv":
			tint = RED
		elif d.kind == "green":
			tint = GREEN
		c.draw_line(Vector2(d.x, d.y - 20),Vector2(d.x, d.y - 65),Color(tint,0.45),5)
		monitor(Vector2(d.x,d.y),1.0,0.08*sin(d.y/54),d.kind == "gold",d.kind,g.clock)
		if d.kind == "dv":
			box(d.x-49,d.y-87,98,32,Color("ae1030"))
			label("SCHIVA!",d.x-49,d.y-63,21,Color.WHITE,98)
		elif d.kind == "gold":
			box(d.x-30,d.y-69,60,32,GOLD)
			label("x2",d.x-30,d.y-45,23,INK,60)
	if g.flash:
		c.draw_rect(Rect2(0,0,1152,648),Color(RED,g.flash*0.6))
	for r in g.rewards:
		var age: float = 0.95-r.time
		if r.dv and age < 0.55:
			burst(r.pos,age)
		var message := "+%d" % r.points
		var color := ICE
		var w := 108
		if not r.points:
			message = "BADGE REVOCATO"
			w = 238
			color = RED
		elif r.recovered:
			message += "   +%d BADGE" % r.recovered
			w = 245
			color = GREEN
		var px := clampf(r.pos.x-w*0.5,4,1148-w)
		# Keep notifications below the catch line, away from incoming DV warnings.
		var py: float = 589 - age*57
		box(px,py,w,44,INK)
		label(message,px,py+30,22,color,w)
	box(0,0,1152,78,INK,0)
	label("PUNTI",22,28,18,ICE)
	label(run.score,22,63,32)
	var micro: bool = run.rank == run.MICRO
	fitted_label(run.RANKS[run.rank],194,30,23,GOLD if micro else Color.WHITE,330)
	var progress := 1.0
	if run.rank+1 < run.GOALS.size():
		var base = run.GOALS[run.rank]
		var goal = run.GOALS[run.rank+1]
		progress = float(run.score-base)/(goal-base)
		label("Prossimo: %d" % goal,194,71,13,PALE)
	box(194,42,330,10,Color("33486b"),5)
	if progress > 0:
		box(194,42,maxf(10,330*progress),10,ICE,5)
	label("x%d" % mini(5,1+floori(run.streak/5.0)),552,49,30,GOLD,86)
	for i in run.capacity():
		badge(650+46*i,i < run.lives,i == 5)
	box(936,8,72,62,Color("283d60"))
	for i in [960,977]:
		box(i,25,8,28,Color.WHITE,3)
	if g.promotion:
		box(330,93,492,50,GOLD)
		var title: String = "MICROMANAGER  /  6 badge" if micro else "Promosso: " + run.RANKS[run.rank]
		fitted_label(title,330,127,25,INK,492,true)
	elif run.caught < 2 and run.spawned <= 3:
		box(339,563,474,57,INK)
		label("Muovi l’ombrello sotto il monitor",339,600,24,Color.WHITE,474)
