extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.p.folder="user://qa/perf/"
	DirAccess.make_dir_recursive_absolute(g.p.folder)
	g.p.fresh("test")
	g.p.select_level("1-3")
	g.p.d.immune=true
	g.enter_room()
	var r=g.room
	r.hero.position.x=1472
	r.green.next=3
	for i in 80:await process_frame
	g.set_physics_process(false)
	for mode in ["frozen","no actors","no world","no HUD","blank"]:
		if mode=="no actors":
			r.hero.hide()
			for e in r.targets:e.hide()
		if mode=="no world":g.world_layer.hide()
		if mode=="no HUD":g.hud_layer.hide()
		if mode=="blank":g.hide()
		for i in 4:await process_frame
		var start=Time.get_ticks_usec()
		for i in 30:await process_frame
		print(mode," ms ",(Time.get_ticks_usec()-start)/30000.," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	g.mix.finish()
	OS.delay_msec(300)
	quit()
