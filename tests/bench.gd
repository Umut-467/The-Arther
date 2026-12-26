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
	for i in 50:await process_frame
	var start=Time.get_ticks_usec()
	var t=start
	var cpu=0.
	var calls=0
	var values=[]
	for i in 180:
		await process_frame
		var now=Time.get_ticks_usec()
		values.append((now-t)/1000.)
		t=now
		cpu+=Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000
		calls+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	values.sort()
	print("BENCH fps ms p95 physicsMS calls memMB objects targets ",[180000000./(t-start),(t-start)/180000.,values[170],cpu/180,calls/180.,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,Performance.get_monitor(Performance.OBJECT_COUNT),r.targets.size()])
	g.mix.finish()
	OS.delay_msec(260)
	quit()
