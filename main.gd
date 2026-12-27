extends "res://ui/paint.gd"
const PROFILE=preload("res://data/profile.gd")
const ROOM=preload("res://levels/room.gd")
const MIX=preload("res://audio/mixer.gd")
const UI=preload("res://ui/interface.gd")
const CONTROLS=preload("res://combat/controls.gd")
const CARDS=preload("res://cinematics/cards.gd")
var meter=preload("res://ui/performance.gd").new()
var p=PROFILE.new()
var mix=MIX.new()
var keys=CONTROLS.new()
var ui=UI.new()
var cards=CARDS.new()
var movie=preload("res://cinematics/green.gd").new()
var room
var last_camera=-1
var inset=Vector2.ZERO
var world_layer=CanvasLayer.new()
var hud_layer=CanvasLayer.new()
var screen="title"
var skill_return="characters"
var previous="title"
var tick_count=0
var now=0
var opened=0
var age=0
var message=""
var message_end=0
var has_main=false
var has_cheat=false
var theme=-1
var card_open=false
var stage=-1
var selected=0
var category=0
var scroll=0
var drag_start=null
var drag_offset=0
var sketch=52
var jack_index=0
var suspended=false
var shop_exit=-1
var return_screen="map"
var gallery=0
var suite
var back_time=-1000

func apply_options():
	keys.size_factor=p.options.buttons*.01
	if OS.has_feature("mobile"):Engine.max_fps=p.options.fps
	meter.reset(screen=="play" and p.options.meter)
	mix.levels(p.options)
	ui.queue_redraw()

func _ready():
	if "--verify" in OS.get_cmdline_user_args() or "--capture" in OS.get_cmdline_user_args():
		p.folder="user://qa/visual/" if "--capture" in OS.get_cmdline_user_args() else "user://qa/"
		DirAccess.make_dir_recursive_absolute(p.folder)
	add_child(mix)
	world_layer.layer=1
	hud_layer.layer=2
	for layer in [world_layer,hud_layer]:
		layer.scale=Vector2(2,2)
		add_child(layer)
	hud_layer.add_child(ui)
	ui.setup(self)
	hud_layer.add_child(movie)
	hud_layer.add_child(meter)
	meter.game=self
	p.settings(true)
	apply_options()
	cards.finished.connect(func():go(return_screen))
	go("title")
	if "--verify" in OS.get_cmdline_user_args() or "--capture" in OS.get_cmdline_user_args():
		suite=load("res://tests/suite.gd").new()
		suite.run.call_deferred(self)

func _exit_tree():
	p.join_write()
	if p.dirty:p.save()

func _notification(what):
	if not is_node_ready():return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:back()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		focus_lost()
	if what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_WM_WINDOW_FOCUS_IN]:
		suspended=false
		for a in mix.songs:a.stream_paused=false

func focus_lost():
	suspended=true
	keys.release_all()
	if screen=="play":go("pause")
	if screen=="dialogue":cards.silence()
	if room:room.hero.charge=-1
	if not p.d.is_empty():p.save()
	mix.quiet()
	for a in mix.songs:a.stream_paused=true

func note(s):
	if s!="":
		message=s
		message_end=now+1450

func layout():
	var win=get_window()
	var wide=win.size.x*9>win.size.y*16 and screen=="play" and room and room.green
	win.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND if wide else Window.CONTENT_SCALE_ASPECT_KEEP
	var prior=inset
	inset=Vector2(round((get_viewport_rect().size.x-1280.)*.5),0) if wide else Vector2.ZERO
	position=inset
	hud_layer.offset=inset
	world_layer.offset+=inset-prior

func go(to):
	if to in ["map","badges","characters"] and p.d.is_empty():to="title"
	if screen=="play" and to!="play":
		p.join_write()
		if p.dirty:p.save()
	keys.release_all()
	mix.quiet()
	drag_start=null
	if room:
		room.hero.charge=-1
		room.hero.contact=-1
		room.visible=to in ["play","pause","cheat","lost","won"]
	screen=to
	meter.reset(to=="play" and p.options.meter)
	layout()
	opened=now
	age=0
	message_end=0
	ui.held_id=""
	ui.hits.clear()
	match to:
		"title":
			has_main=not p.read_slot("main").is_empty()
			has_cheat=not p.read_slot("cheat").is_empty()
			dispose_room()
			mix.song("dusk")
		"map":
			dispose_room()
			theme=-1
			stage=-1
			scroll=0
			selected=p.d.hero
			mix.song("dusk")
		"shop":
			shop_exit=-1
			mix.song("bob")
		"play":mix.song("dusk")
		"won":
			mix.song("win")
			if p.d.hero==0:mix.effort("joy")
		"lost":mix.song("lose")
		"dialogue":cards.start(p.d.get("hero",0),mix)
		"gallery","jack":gallery=now
	mix.cue("tap",3)
	ui.queue_redraw()

func dispose_room():
	if room:
		world_layer.remove_child(room)
		room.queue_free()
		room=null

func film(first,end):
	if screen=="film":return
	go("film")
	movie.start(self,first,end)

func enter_room():
	dispose_room()
	if not p.begin():
		note("Kayıt yazılamadı")
		return
	room=ROOM.new()
	world_layer.add_child(room)
	room.setup(self)
	go("play")
	if p.d.stage=="1-1":
		for id in range(1,6):
			if not p.d.ledger.has("scene%d"%id):
				film(id,5)
				break

func resume(key):
	if p.open(key):
		if p.d.active:enter_room()
		else:go("map")
	elif key=="test":
		if p.fresh("test"):go("map")
	else:note("Kayıt okunamadı")

func back():
	if back_time==now:return
	back_time=now
	match screen:
		"title":get_tree().quit()
		"confirm","developer","map":
			if screen=="map" and theme>=0:
				theme=-1
				stage=-1
			else:go("title")
		"play":go("pause")
		"pause","cheat":go("play")
		"shop":act("exit")
		"settings":go(previous)
		"characters","badges":go("map")
		"skill":go("characters")
		"lost":go("title")
		"won":go("map")
		"dialogue":cards.close()
		"gallery","jack":go(return_screen)

func act(id):
	var part=id.split("/")
	var j=int(part[1]) if part.size()>1 else 0
	match part[0]:
		"option":
			var opt=part[1]
			var choices={"buttons":[90,100,110,120],"opacity":[45,65,85,100],"fps":[60,90,120]}
			if choices.has(opt):
				var items=choices[opt]
				p.options[opt]=items[(items.find(p.options[opt])+1)%items.size()]
			else:p.options[opt]=not p.options[opt]
			p.settings()
			apply_options()
			mix.cue("tap",2)
		"quick":
			if p.open("main"):
				selected=p.d.hero
				go(part[1])
			elif not has_main and p.fresh("main"):go(part[1])
		"back":back()
		"new":
			if has_main:go("confirm")
			else:act("fresh")
		"fresh":
			if p.fresh("main"):go("map")
		"continue":resume("main")
		"test":resume("test")
		"cheated":resume("cheat")
		"settings":
			previous=screen
			go("settings")
		"title","map","characters","badges","pause","cheat","play","developer","skill":go(id)
		"tools":
			if p.slot=="test":go("developer")
		"room":
			p.select_level(R.LAB)
			enter_room()
		"retry":enter_room()
		"green":
			if theme==0 and stage>=0 and p.unlocked(stage+1):
				p.select_level("1-"+str(stage+1))
				enter_room()
		"theme":
			theme=j
			card_open=false
			opened=now
			stage=0
			if j==0:
				for k in [2,1]:
					if p.unlocked(k+1):stage=k;break
			mix.cue("tap",3)
		"stage":
			stage=j
			card_open=true
			mix.cue("tap",3)
		"overview":
			theme=-1
			stage=-1
		"scroll":scroll=clampi(scroll+j,0,480)
		"hero":
			selected=j
			category=0
			opened=now
			if j in p.d.heroes:
				p.d.hero=j
				p.select_weapon()
				p.save()
			mix.cue("tap",3)
		"skin":
			if selected in p.d.heroes:
				p.d.skins[selected]=1-p.d.skins[selected]
				p.save()
				mix.cue("tap",3)
		"cat":
			category=j
			mix.cue("tap",3)
		"upgrade":
			var result=p.upgrade(selected,category,now)
			note(result)
			if result=="Yükseltildi":mix.cue("buy",1)
		"volume":
			var key=["music","effects","voice"][j]
			p.options[key]=clampi(p.options[key]+int(part[2]),0,100)
			p.settings()
			mix.levels(p.options)
			if j==2:mix.talk("Bob",167)
			else:mix.cue("tap",3)
		"range":
			p.options.range=j
			p.settings()
			mix.cue("air",1)
		"buy":
			if shop_exit<0:
				var result=p.buy(j,now)
				note(result)
				if result=="Satın alındı":mix.cue("buy",1)
		"exit":
			if shop_exit<0:
				shop_exit=now
				mix.cue("door",3)
		"mod":
			if p.cheat(j):
				if j==1:room.hero.hp=p.stat(0)
				note("Hileli kopya kaydedildi")
		"dialogue","gallery","jack":
			return_screen=screen
			go(id)
		"pose":
			jack_index=posmod(jack_index+j,UI.Rig.Motion.GALLERY.size())
			gallery=now
		"sketch":
			sketch=52+posmod(sketch-52+j,30)
			gallery=now
		"skip":cards.tap(true)

func _input(event):
	if suspended:return
	if event is InputEventKey:
		if event.echo:return
		var code=event.keycode
		if screen=="film" and event.pressed:
			movie.tap(code==KEY_ESCAPE)
			return
		if code==KEY_ESCAPE and event.pressed:
			back()
			return
		if screen=="dialogue" and event.pressed:
			cards.tap()
			return
		if screen=="play":
			if event.pressed:
				match code:
					KEY_E:room.tap_door((Vector2(R.DOOR,212)*world_layer.scale+world_layer.offset)/2)
					KEY_H:room.hero.use_heart()
					KEY_Q:cycle()
					KEY_P:go("pause")
			if code in keys.KEYS:keys.set_key(-int(code)-5,keys.KEYS[code],event.pressed)
		elif event.pressed and code==KEY_ENTER:
			match screen:
				"title":act("continue" if has_main else "new")
				"map","lost":enter_room()
				"pause":go("play")
				"shop":act("exit")
				"won":go("map")
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		point(-1,(event.position-inset)*.5,event.pressed)
	elif event is InputEventScreenTouch:point(event.index,(event.position-inset)*.5,event.pressed)
	elif event is InputEventScreenDrag:point(event.index,(event.position-inset)*.5,true,true)
	elif event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT:point(-1,(event.position-inset)*.5,true,true)

func cycle():
	p.select_weapon(true)
	p.save()
	mix.cue("clack",3)

func point(idx,pos,pressed,drag=false):
	if screen=="film":
		if pressed and not drag:movie.tap(pos.x>=535 and pos.y<75)
		return
	if screen=="play":
		if room.hero.death>=0 or room.knock>=0:return
		if pressed and not drag:
			if Rect2(6,6,39,40).has_point(pos):go("pause");return
			if Rect2(570,6,63,38).has_point(pos):go("cheat");return
			if Rect2(92,38,36,34).has_point(pos):room.hero.use_heart();return
			if Rect2(161,38,89,34).has_point(pos) and p.d.weapon>=0:cycle();return
			if room.tap_door(pos+inset*.5):return
		keys.pointer(idx,pos,pressed,true,drag)
		return
	if screen=="map" and theme<0:
		if drag and drag_start!=null:
			scroll=clampi(drag_offset+int(drag_start.x-pos.x),0,480)
			return
		if pressed and not drag and pos.y>55 and pos.y<232:
			drag_start=pos
			drag_offset=scroll
			return
		if not pressed and drag_start!=null:
			var a=drag_start
			drag_start=null
			if pos.distance_to(a)<12:ui.click(pos)
			return
	if screen not in ["map","dialogue"] and not drag:
		ui.queue_redraw()
		if pressed:
			ui.held_id=""
			for b in ui.hits:
				if b[0].has_point(pos):
					ui.held_id=b[1]
					break
		else:
			var action=ui.held_id
			ui.held_id=""
			for b in ui.hits:
				if action==b[1] and b[0].has_point(pos):
					act(action)
					break
		return
	if pressed and not drag:
		if screen=="dialogue":cards.tap(pos.x>542 and pos.y<60)
		else:ui.click(pos)

func _physics_process(_delta):
	if suspended:return
	tick_count+=1
	var delta=roundi(tick_count*1000./60)-now
	now+=delta
	age=now-opened
	keys.tick(now)
	if screen=="play":
		p.batching=true
		room.tick(delta,keys)
		p.flush_frame()
		keys.edges.clear()
		keys.taps.clear()
	elif screen=="film":movie.tick(delta)
	elif screen=="dialogue":cards.tick(delta)
	elif screen=="shop":
		if age<delta*2 and age>=delta:mix.talk("Bob",167)
		if shop_exit>=0 and now-shop_exit>=250:go("play")
	mix.tick(now,screen in ["film","dialogue"],screen=="play" and room and room.hero.position.x>990 and not room.cleared())
	ui.update_actors()
	ui.refresh()
	if tick_count%3==0 or age<25 or (room and room.visible and room.camera!=last_camera):
		if room:last_camera=room.camera
		queue_redraw()

func _draw():
	if screen in ["film","shop","characters"]:return
	if inset.x>0:
		draw_texture_rect(SKY,Rect2(-inset.x/2,0,640+inset.x,360),false)
	sky(room.n if room and room.visible else now,int(pingpong(room.camera,785)) if room and room.visible else int(pingpong(now*.015,785)))
	if screen=="title" or screen=="confirm" or screen=="developer":
		draw_texture(OAK,Vector2(-123,0))
		draw_texture(OAK,Vector2(538,0))
		deck(0,297,640,63)

