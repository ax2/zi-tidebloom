extends "res://ui/screens.gd"

const Journal = preload("res://core/journal.gd")
const Music = preload("res://audio/music.gd")
var journal := Journal.new()
var audio := Music.new()
var testing := false

var elapsed := 0.0
var date: String:
	get: return Time.get_date_string_from_system()

func _ready() -> void:
	add_child(audio)
	if not testing: journal.restore(game)
	game.calendar(date)
	audio.enabled = game.book.sound and not testing
	Engine.max_fps = 60
	set_process(true)
	queue_redraw()

func _save() -> void:
	if current=="game" and game.r.phase=="play": game.r.pending=picks.duplicate()
	if not testing and not journal.save(game):
		notice("存档写入失败")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready():
		_save()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back()

func _process(dt: float) -> void:
	if game.book.motion: clock += dt
	flight = maxf(0,flight-dt)
	transition = maxf(0,transition-dt)
	message_left = maxf(0,message_left-dt)
	elapsed += dt
	if elapsed >= 0.033:
		elapsed = 0.0
		if game.book.motion or message_left>0 or message!="":
			queue_redraw()
			if message_left==0: message=""

func _draw() -> void:
	var playing := current=="game"
	var sunset: bool = playing and (game.slot=="daily" or (game.r.island-1)%8>=4)
	backdrop(sunset)
	layout()
	if playing:
		table()
	else:
		harbor()
	if panel!="":
		zones.clear()
		overlay()
	if message_left>0:
		var here := Vector2(center.x,extent.y*0.135 - 15*(1-minf(1,message_left)))
		box(here,Vector2(420,58),NIGHT,29,GOLD,1,10)
		label(here,message,23,PAPER,true,FONT,380)

func notice(value: String, duration:=1.5) -> void:
	message = value
	message_left = duration

func _zone(pos: Vector2) -> String:
	var local := (pos-offset)/zoom
	for key in zones:
		if zones[key].has_point(local): return key
	return ""

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var next := _zone(event.position)
		if focused != next:
			focused = next
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var key := _zone(event.position)
		if event.pressed:
			held = key
		else:
			if held!="" and key==held:
				activate(key)
			held = ""
		queue_redraw()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE: back()
			KEY_ENTER,KEY_SPACE:
				if zones.has("play"): activate("play")
				elif zones.has("free"): activate("free")
				elif zones.has("begin"): activate("begin")
			KEY_H:
				if zones.has("hint"): activate("hint")
			KEY_R:
				if zones.has("swap"): activate("swap")
			_:
				if event.keycode>=KEY_1 and event.keycode<=KEY_6:
					var id := "card"+str(event.keycode-KEY_1)
					if zones.has(id): activate(id)

func back() -> void:
	if panel in ["victory","gift","lost"]:
		go_home()
	elif panel!="":
		panel = ""
	elif current=="game":
		if game.r.phase=="play" and not picks.is_empty():
			picks.clear()
			_save()
		else:
			go_home()
	elif OS.has_feature("mobile"):
		get_tree().quit()
	queue_redraw()

func go_home() -> void:
	_save()
	current = "home"
	panel = ""
	picks.clear()

func enter(key: String) -> void:
	current = "game"
	panel = ""
	picks.clear()
	game.resume(key)
	if game.r.get("pending",[]) != []: picks=game.r.pending.duplicate()
	transition = 0.32

func activate(key: String) -> void:
	game.calendar(date)
	message_left = 0
	flight = 0
	focused = ""
	if key.begins_with("card") or key.begins_with("pick"):
		var index := int(key.substr(4))
		if picks.has(index):
			picks.erase(index)
			flight=0
			audio.note(0)
		elif picks.size()<3:
			picks.append(index)
			flight = 0.2 if game.book.motion else 0.0
			audio.note(picks.size())
		else:
			notice("点已选牌可撤回")
		_save()
		queue_redraw()
		return
	audio.note(1)
	match key:
		"free":
			if not game.saves.free.is_empty():
				enter("free")
			elif not game.book.seen:
				game.start(randi(),0,0,"",true)
				enter("free")
			else:
				panel="setup"
		"daily":
			if game.saves.daily.is_empty() or game.saves.daily.date!=date:
				game.start(int(date.replace("-","")),0,1,date)
			enter("daily")
		"begin":
			game.start(randi(),game.book.ship,game.book.level)
			enter("free")
		"ship+","ship-":
			game.book.ship=posmod(game.book.ship+(1 if key=="ship+" else -1),4)
		"level+","level-":
			game.book.level=posmod(game.book.level+(1 if key=="level+" else -1),3)
		"sound":
			game.book.sound = not game.book.sound
			audio.enabled = game.book.sound and not testing
			audio.note(3)
		"motion":
			game.book.motion = not game.book.motion
			transition = 0.0
		"home": go_home()
		"help","atlas","week","bag","breakdown","confirm","settings":
			panel=key
			page=0
		"close": panel=""
		"page+": page+=1
		"page-": page-=1
		"clear": picks.clear()
		"hint":
			if game.r.hint:
				picks = game.suggestion()
				game.r.hint=false
				notice("已选出本手最高分组合")
		"swap":
			if game.swap_cards(picks):
				picks.clear()
				transition=0.22
				audio.note(2)
		"play":
			var preview := game.forecast(picks)
			var before: int = game.book.xp
			var stamps: int = game.book.stamps
			if game.play(picks):
				picks.clear()
				audio.note(5 if game.r.phase in ["victory","gift"] else 4)
				transition=0.32
				notice(preview.label+"   +"+str(preview.points),0.78)
				if stamps < game.book.stamps: notice("每周委托完成   ·   航历 +15")
				for ship in game.SHIPS:
					if before < ship[2] and game.book.xp >= ship[2]:
						notice("新船解锁  ·  "+ship[0])
		"finish","abandon":
			game.saves[game.slot]={}
			go_home()
		"retry":
			if game.slot=="daily":
				game.start(int(date.replace("-","")),0,1,date)
				enter("daily")
			else:
				game.saves.free={}
				go_home()
				panel="setup"
		"onward":
			panel=""
			game.onward()
		_:
			if key.begins_with("gift"):
				game.take(int(key.substr(4)))
				panel=""
				transition=0.32
				audio.note(4)
	if current=="game" and panel=="" and game.r.phase!="play":
		panel=game.r.phase
	_save()
	queue_redraw()
