extends SceneTree
var g
var errors=0
var total=0
var out=OS.get_environment("PROOF")
func _initialize():
	run.call_deferred()
func frames(num):
	for i in num:await physics_frame
func check(ok,what):
	total+=1
	print("V2_CHECK ", "OK " if ok else "FAILED ",what)
	if not ok:errors+=1
func snap(tag):
	if out=="":return
	RenderingServer.render_loop_enabled=true
	await RenderingServer.frame_post_draw
	var status=root.get_texture().get_image().save_png(out+"/"+tag+".png")
	RenderingServer.render_loop_enabled=false
	if status!=OK:check(false,"capture "+tag)
func stage(level):
	g.go("title")
	g.act("fresh")
	if level==1:
		g.act("theme/0")
		await frames(2)
		await snap("00-map")
		g.act("stage/0")
		await frames(2)
		await snap("00-stage")
		g.act("green")
	else:
		g.p.select_level("1-"+str(level))
		g.enter_room()
	if g.screen=="film":
		await frames(10)
		await snap("01-lab")
		for i in 6:
			if g.screen=="film":g.movie.tap(true)
	await frames(4)
	check(g.screen=="play","stage "+str(level))
func water(h,y):
	var z=g.room.green.course.zones[7]
	var x=z.position.x+(190.+z.path[0][2])*.5
	h.position=Vector2(x,y)
	h.velocity=Vector2.ZERO
	h.peak_y=y
	h.protect=0
	var old=h.hp
	for i in 80:
		await physics_frame
		if h.splash_at>=0:break
	check(h.splash_at>=0 and old-h.hp==12,"water hp / entry "+str([old,h.hp,h.position]))
	await frames(8)
	check(h.rig.mode==201 and absf(h.position.x-x)<1.,"flail, no warp")
	if y>200:await snap("02-water")
	var low=290.
	for i in 88:
		await physics_frame
		low=minf(low,h.position.y)
		if h.spring and h.velocity.y>=0:break
	var height=276.-low
	if y<200:await snap("03-spring")
	check(absf(h.position.x-x)<1. and absf(height-h.rebound)<3.,"rise "+str([height,h.rebound]))
	return height
func corner(dir):
	await stage(3)
	var r=g.room
	var w=r.green
	var h=r.hero
	w.next=w.waves.size()
	g.p.d.ledger.scene6=true
	h.position=Vector2(w.GATE+2,259)
	w.course.stream(h.position.x)
	await frames(5)
	var b=w.boss
	check(b!=null,"guardian "+str(dir))
	if not b:return
	h.position.x=w.GATE+(2 if dir>0 else 545)
	b.position.x=w.GATE+(104 if dir>0 else 443)
	await frames(3)
	var k=1 if dir>0 else 0
	g.keys.set_key(k,k,true)
	await frames(31)
	check((b.position.x-h.position.x)*dir>=46 and h.position.y>250,"ground blocks "+str(dir))
	await snap("04-corner"+str(dir))
	var low=270.
	var crossed=false
	var jumps=0
	for i in 242:
		if h.is_on_floor() and not g.keys.down[3]:
			g.keys.set_key(3,3,true)
			jumps+=1
		elif h.velocity.y>=0:g.keys.set_key(3,3,false)
		await physics_frame
		low=minf(low,h.position.y)
		if (h.position.x-b.position.x)*dir>52:
			crossed=true
			break
	g.keys.release_all()
	await snap("05-escape"+str(dir))
	check(crossed and low<=119,"escape "+str([dir,low,jumps,h.position,b.position,h.hp]))
func clip(tag,count):
	for i in count:
		await snap(tag+"-%03d"%i)
		await frames(2)
func poses():
	await stage(2)
	var r=g.room
	var h=r.hero
	var w=r.green
	g.p.d.immune=true
	g.keys.set_key(2,2,true)
	await clip("jack",26)
	await frames(22)
	g.keys.set_key(2,2,false)
	await clip("jack-strike",11)
	await frames(27)
	h.position.x=235
	await frames(3)
	var a=r.targets[0]
	var ok=a.evade()
	print("V2_DODGE ",ok)
	await clip("dodge",10)
	h.position=Vector2(350,139)
	h.velocity=Vector2.ZERO
	await frames(4)
	await clip("pursuit",40)
	print("V2_PLATFORM ",[h.position,a.position,a.state,a.last_jump])
func run():
	RenderingServer.render_loop_enabled=false
	g=load("res://main.tscn").instantiate()
	g.p.folder="user://qa/v2/"
	DirAccess.make_dir_recursive_absolute(g.p.folder)
	root.add_child(g)
	await frames(8)
	await snap("00-menu")
	g.act("settings")
	g.act("option/meter")
	var expected=g.p.options.meter
	g.p.options.meter=not expected
	g.p.settings(true)
	check(g.p.options.meter==expected,"persistent meter")
	await frames(3)
	await snap("00-settings")
	g.go("map")
	check(g.screen=="title","empty profile guard")
	await stage(1)
	var r=g.room
	var h=r.hero
	var w=r.green
	w.next=5
	for i in [1,7]:
		h.position.x=3000+1520*i+210
		w.course.stream(h.position.x)
		h.position.y=226
		await frames(3)
		await snap("route"+str(i))
	w.next=5
	var small=await water(h,245.)
	var large=await water(h,90.)
	check(absf(small-107.)<4 and large>small+48,"drop-dependent rebound")
	g.keys.set_key(0,0,true)
	await frames(20)
	g.keys.release_all()
	await frames(44)
	check(h.is_on_floor(),"steer to bank "+str(h.position))
	g.keys.set_key(2,2,true)
	await frames(75)
	await snap("06-charge")
	g.keys.set_key(2,2,false)
	await frames(9)
	check(h.move_id==6,"power punch "+str(h.move_id))
	await snap("07-punch")
	for dir in [1,-1]:await corner(dir)
	await poses()
	print("V2_TOTAL ",total," FAILED ",errors)
	g.mix.finish()
	OS.delay_msec(300)
	RenderingServer.render_loop_enabled=true
	quit(int(errors>0))
