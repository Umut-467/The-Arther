extends SceneTree
# Capture sampled gameplay. No direct manipulation of character transforms or damage.
func _initialize():run.call_deferred()
func run():
	RenderingServer.render_loop_enabled=false
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	var p=g.p
	p.folder="user://qa/record/"
	DirAccess.make_dir_recursive_absolute(p.folder)
	p.fresh("main")
	g.go("map")
	g.act("theme/0")
	g.act("stage/0")
	g.act("green")
	var r=g.room
	var h=r.hero
	var k=g.keys
	var frames=0
	var ticks=0
	var folder=OS.get_environment("REPLAY_DIR")
	var actions={}
	while ticks<720:
		await physics_frame
		if g.screen=="film":
			g.movie.tap(true)
			continue
		if g.screen!="play":break
		var delta=500.
		for e in r.targets:
			if e.available and abs(e.position.x-h.position.x)<abs(delta):delta=e.position.x-h.position.x
		var chase=abs(delta)>33 or delta*h.dir<0
		k.set_key(0,0,chase and delta<0)
		k.set_key(1,1,chase and delta>=0)
		k.set_key(3,3,h.position.x>865 and h.position.x<975)
		if ticks>=55 and ticks<132:
			k.set_key(2,2,true)
		elif k.down[2]:k.set_key(2,2,false)
		elif abs(delta)<45 and ticks%6==0:
			k.set_key(2,2,true)
			k.set_key(2,2,false)
		actions[h.rig.mode]=true
		if ticks%4==0 and folder!="":
			RenderingServer.render_loop_enabled=true
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png(folder+"/%04d.png"%frames)!=OK:
				quit(1)
				return
			RenderingServer.render_loop_enabled=false
			frames+=1
		ticks+=1
	print("Replay ",[ticks,frames,r.n,r.hero.position,p.d.run,actions.keys()])
	g.mix.finish()
	OS.delay_msec(300)
	quit(int(ticks<720 or p.d.run[1]<1))
