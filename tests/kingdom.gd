extends SceneTree
var g
var p
var errors=0
var count=0
var out=OS.get_environment("KINGDOM_SHOTS")
func _initialize():
	run.call_deferred()
func frames(num):
	for i in num:await physics_frame
func expect(ok,msg):
	count+=1
	print("OK " if ok else "FAIL ",msg)
	if not ok:errors+=1
func snap(name):
	if out=="":return
	RenderingServer.render_loop_enabled=true
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png(out+"/"+name+".png")==OK,name)
	RenderingServer.render_loop_enabled=false

func scene(num):
	expect(g.screen=="film" and g.movie.id==num,"intro "+str(num))
	var safety=0
	while g.screen=="film" and g.movie.id==num and safety<400:
		if safety==8:await snap("film"+str(num))
		if num==1 and g.movie.frame in [64,65,108,109]:await snap("lab"+str(g.movie.frame))
		if num==2 and g.movie.frame in [94,95]:await snap("bed"+str(g.movie.frame))
		if num==5 and g.movie.frame in [114,115]:await snap("wave"+str(g.movie.frame))
		g.movie.tick(130)
		if g.movie.line!="":g.movie.tap(false)
		safety+=1
	expect(safety<400,"dialogue advances "+str(num))

func run():
	RenderingServer.render_loop_enabled=false
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	p=g.p
	p.folder="user://qa/green"+("vis" if out!="" else "")+"/"
	DirAccess.make_dir_recursive_absolute(p.folder)
	p.fresh("main")
	expect(p.unlocked(1) and not p.unlocked(2),"fresh slot gates")
	for stage in 3:
		g.go("map")
		g.act("theme/0")
		expect(g.stage==stage,"current route "+str(stage))
		await snap("map"+str(stage))
		g.act("stage/"+str(stage))
		if stage==0:await snap("routeCard")
		g.act("green")
		var room=g.room
		var world=room.green
		var hero=room.hero
		expect(room.shop_here==(stage==1),"shop placement")
		if stage==0:
			for i in [1,2,3]:await scene(i)
			hero.position.x=186
			await frames(3)
			await scene(4)
			hero.position.x=257
			await frames(3)
			await scene(5)
		await frames(5)
		expect(room.targets.is_empty(),"empty until trigger")
		var totals=[0,0,0]
		for wave in world.waves.size():
			hero.position.x=world.MARKS[wave]+1
			await frames(6)
			expect(room.targets.size()==world.waves[wave].length() and not room.targets[0].available,"drop "+str(wave))
			await frames(28)
			if wave in [0,2]:await snap("level%d_%d"%[stage,wave])
			for enemy in room.targets:
				totals["ABC".find(enemy.type)]+=1
			if wave==0 and stage==0:
				var e=room.targets[0]
				e.hit(10,hero.position.x,1)
				e.hit(10,hero.position.x,1)
				expect(e.available,"Arthur survives two")
				e.hit(10,hero.position.x,1)
				expect(not e.available,"Arthur three hits")
			if stage==2 and wave==0:
				var c=room.targets[0]
				hero.position.x=c.position.x-95
				await frames(89)
				expect(c.dash_hits.size()>=2 and room.targets[1].hp==17 and room.targets[2].hp==17,"Bruss friendly hits once")
			for e in room.targets:e.hit(1000,e.position.x+2,6)
			await frames(13)
			expect(room.targets.is_empty(),"wave cleared")
		expect(totals==[[10,2,0],[9,6,3],[7,8,6]][stage],"counts "+str(totals))
		if stage==2:
			hero.position.x=3050
			await frames(2)
			await scene(6)
			await frames(4)
			var boss=world.boss
			expect(boss.hp==900 and not boss.grabbable(),"guardian")
			var prior_hp=hero.hp
			hero.position.x=boss.position.x-64
			await frames(52)
			await snap("Stomp")
			await frames(60)
			expect(hero.hp==prior_hp-12,"stomp 12 "+str([prior_hp,hero.hp]))
			hero.position.x=boss.position.x-64
			await frames(73)
			await snap("Hands")
			await frames(55)
			expect(hero.hp==prior_hp-27,"slam 15 "+str([prior_hp,hero.hp]))
			boss.hit(330,hero.position.x,1)
			hero.protect=0
			hero.damage(400)
			await frames(55)
			expect(g.screen=="lost","boss defeat screen")
			g.act("retry")
			await frames(6)
			world=g.room.green
			expect(g.screen=="play" and world.boss.hp==900 and p.d.flag==3040,"boss retry without scene")
			world.boss.hit(900,3100,1)
			await frames(79)
			await scene(7)
		else:
			hero.position.x=room.end_x
			await frames(3)
		expect(g.screen=="won" and p.d.run[1]==[12,18,21][stage],"results "+str(stage))
		await snap("won"+str(stage))
	expect(p.open("main") and p.d.done.size()==3 and p.d.counts[0]==51 and p.d.counts[3]==1,"persistent 51 + boss")
	p.fresh("test")
	g.enter_room()
	await frames(4)
	for w in 6:
		var r=g.room
		r.projectile(w,Vector2(80,80),1)
		var s=r.shots.back()
		await frames(9)
		await snap("shot"+str(w))
		await frames(55)
		expect(r.shots.is_empty() and s[4]==r.REACH[w],"range "+str(w))
	print("TOTAL ",count," FAILED ",errors)
	g.mix.finish()
	OS.delay_msec(270)
	RenderingServer.render_loop_enabled=true
	quit(int(errors>0))
