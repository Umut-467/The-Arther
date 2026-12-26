extends SceneTree
var g
func _initialize():
	run.call_deferred()
func run():
	RenderingServer.render_loop_enabled=false
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	var p=g.p
	p.folder="user://qa/travel/"
	DirAccess.make_dir_recursive_absolute(p.folder)
	p.fresh("main")
	for stage in 3:
		g.go("map")
		g.act("theme/0")
		g.act("green")
		var r=g.room
		var h=r.hero
		for i in 6000:
			await physics_frame
			if g.screen=="won" or g.screen=="lost":break
			if g.screen=="film":
				g.movie.tap(true)
				continue
			var k=g.keys
			var x=h.position.x
			var delta=500.
			var target
			for e in r.targets:
				if not e.available:continue
				if abs(e.position.x-x)<abs(delta):
					target=e
					delta=e.position.x-x
			var chase=not target or abs(delta)>34 or delta*h.dir<0
			if target and h.position.y<target.position.y-43:
				delta=100.
				chase=true
			if target and target.boss and p.d.ammo[3]>0:
				if p.d.weapon!=3:g.cycle()
				if delta*h.dir>0:chase=false
			k.set_key(0,0,chase and delta<0)
			k.set_key(1,1,chase and delta>=0)
			k.set_key(4,4,target and target.boss and p.d.weapon==3)
			var continue_attack=true
			var jump=x>867 and x<970
			if target:
				if target.boss:
					var lead=(800 if target.attack==111 else 1100)-target.state_age
					jump=target.state=="wind" and lead<370 and lead>0
					if target.state=="wind" and lead>0 and lead<920:continue_attack=false
				elif target.position.y<h.position.y-28 and abs(delta)<52:jump=true
				if continue_attack and not k.down[4] and abs(delta)<45 and i%6==0:
					k.set_key(2,2,true)
					k.set_key(2,2,false)
			k.set_key(3,3,jump)
			if i%500==0:print("pos ",h.position," hp ",h.hp," run ",p.d.run," near ",delta," ",target.hp if target else null)
		print("level ",stage+1," ",g.screen," ",p.d.run)
		if g.screen!="won":
			g.mix.finish()
			OS.delay_msec(270)
			quit(1)
			return
	g.mix.finish()
	OS.delay_msec(270)
	quit()
