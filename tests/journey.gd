extends SceneTree
var g
var ticks=0
var defeats=0
var samples=[]
var hits=0
var drops=0
var passes=0
func _initialize():
	run.call_deferred()
func key(k,on):
	if g.keys.down[k]!=on:g.keys.set_key(k,k,on)
func steer(r):
	var h=r.hero
	var w=r.green
	var x=h.position.x
	var y=h.position.y
	var z=w.course.zone(x)
	var dir=1
	var jump=false
	var punch=false
	var dist=INF
	var target=null
	for e in r.targets:
		if not e.available:continue
		var score=absf(e.position.x-x)+absf(e.position.y-y)*.5
		if score<dist:
			dist=score
			target=e
	if x>=868 and x<969 and y>229:jump=true
	if z:
		var u=x-z.position.x
		if not z.ground_path:
			for a in z.path:
				var box=a[3]
				var edge=box.position.x+a[2]*.5
				if absf(y-box.position.y+5)<7 and u>edge-23 and u<edge+13 and edge<1500:
					jump=true
		for c in z.crates:
			if not c[3] and c[1]==7 and c[0].x-u>=0 and c[0].x-u<39 and y>232:punch=true
	if target:
		var dx=target.position.x-x
		var dy=target.position.y-y
		var side=1 if dx>=0 else -1
		dir=side
		var range_x=59 if target.boss else 38
		if abs(dx)<range_x and side==h.dir:
			dir=0
			punch=absf(dy)<38
		if dy< -29 and abs(dx)<82:jump=true
		if dy>42 and abs(dx)<67:dir=1 if x<w.left_edge+290 else -1
		if target.boss and target.state=="wind":
			var time=(800 if target.attack==111 else 1100)-target.state_age
			if time>=0 and time<840:punch=false
			if time>0 and time<370:jump=true
	if h.grip:
		dir=0 if not h.released else h.dir
	if h.splash_at>=0 and h.splash_at==h.n:drops+=1
	key(0,dir<0)
	key(1,dir>0)
	if h.is_on_floor() and not g.keys.down[3] and jump:key(3,true)
	elif h.velocity.y>=0:key(3,false)
	if punch and ticks%5==0:
		key(2,true)
		key(2,false)
func run():
	seed(938)
	g=load("res://main.tscn").instantiate()
	g.p.folder="user://qa/paths/"
	DirAccess.make_dir_recursive_absolute(g.p.folder)
	root.add_child(g)
	g.p.fresh("main")
	for k in range(1,4):
		g.go("map")
		g.p.select_level("1-"+str(k))
		g.enter_room()
		var record=0.
		var stalled=0
		var origin=ticks
		var last=0
		for i in 46000:
			var r=g.room
			if g.screen=="won":
				passes+=1
				break
			if g.screen=="lost":
				defeats+=1
				g.act("retry")
				await physics_frame
				continue
			if g.screen=="film":
				g.movie.tap(true)
			elif g.screen=="play":
				steer(r)
				var pos=r.hero.position.x
				if pos>record or r.profile.d.run[1]>last:
					stalled=0
					last=r.profile.d.run[1]
					record=maxf(record,pos)
				else:stalled+=1
				if stalled>2200:break
			await physics_frame
			ticks+=1
			if ticks%5400==0:
				samples.append([ticks,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,Performance.get_monitor(Performance.OBJECT_COUNT)])
		var r=g.room
		print("V2_ROUTE ",[k,g.screen,ticks-origin,record,r.hero.position,r.hero.hp,r.green.next,r.targets.map(func(e):return [e.type,e.position,e.state,e.hp]),r.end_x,r.profile.d.run])
	print("V2_JOURNEY [stages,seconds,falls,deaths] ",[passes,ticks/60.,drops,defeats]," [tick,MiB,objects] ",samples)
	g.mix.finish()
	OS.delay_msec(300)
	quit()
