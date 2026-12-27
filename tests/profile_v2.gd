extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.p.folder="user://qa/cost/"
	DirAccess.make_dir_recursive_absolute(g.p.folder)
	g.p.fresh("test")
	g.p.select_level("1-3")
	g.p.d.immune=true
	g.enter_room()
	var r=g.room
	r.hero.position.x=1472
	r.green.next=3
	for j in 50:await process_frame
	for mode in ["live","frozen","poses","world","hud","empty"]:
		if mode=="frozen":g.set_physics_process(false)
		if mode=="poses":
			r.hero.hide()
			for enemy in r.targets:enemy.hide()
		if mode=="world":g.world_layer.hide()
		if mode=="hud":g.hud_layer.hide()
		if mode=="empty":g.hide()
		for j in 5:await process_frame
		var samples=[]
		var calls=0
		var at=Time.get_ticks_usec()
		for j in (180 if mode=="live" else 42):
			await process_frame
			var cur=Time.get_ticks_usec()
			samples.append((cur-at)*.001)
			at=cur
			calls+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		samples.sort()
		var n=samples.size()
		print("V2_PROFILE ",mode," [median,p95,p99,slow,calls,mib,enemies] ",[samples[n/2],samples[ceili(n*.95)-1],samples[ceili(n*.99)-1],samples.filter(func(x):return x>33.3).size(),calls/n,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,r.targets.size()])
	g.mix.finish()
	OS.delay_msec(280)
	quit()
