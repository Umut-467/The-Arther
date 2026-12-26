extends SceneTree
func _initialize():start.call_deferred()
func start():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.p.folder="user://qa/soak/"
	DirAccess.make_dir_recursive_absolute(g.p.folder)
	g.p.fresh("test")
	g.p.select_level("1-3")
	g.p.d.immune=true
	g.enter_room()
	var r=g.room
	r.hero.position.x=1472
	r.green.next=3
	var begin=Time.get_ticks_msec()
	var report=0
	var frames=0
	while report<=900:
		await physics_frame
		frames+=1
		g.keys.set_key(3,3,frames%130<4)
		g.keys.set_key(1,1,frames%300<55)
		g.keys.set_key(0,0,frames%300>245)
		var elapsed=Time.get_ticks_msec()-begin
		if elapsed>=report*1000:
			print("seconds frames memory objects nodes enemies screen ",[elapsed/1000.,frames,Performance.get_monitor(Performance.MEMORY_STATIC),Performance.get_monitor(Performance.OBJECT_COUNT),Performance.get_monitor(Performance.OBJECT_NODE_COUNT),r.targets.size(),g.screen])
			report+=60
	g.mix.finish()
	OS.delay_msec(300)
	quit()
