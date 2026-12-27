extends SceneTree
var g
var out=OS.get_environment("ROUTE_PROOF")
var errors=0
var tested=0
func _initialize():run.call_deferred()
func step(n):
	for i in n:await physics_frame
func shot(label):
	if out=="":return
	RenderingServer.render_loop_enabled=true
	await RenderingServer.frame_post_draw
	var file=out+"/"+label+".png"
	if root.get_texture().get_image().save_png(file)!=OK:errors+=1
	RenderingServer.render_loop_enabled=false
func expect(ok,label):
	tested+=1
	if not ok:errors+=1
	print("OK " if ok else "FAIL ",label)
func run():
	RenderingServer.render_loop_enabled=false
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	var p=g.p
	p.folder="user://qa/route-detail/"
	DirAccess.make_dir_recursive_absolute(p.folder)
	p.fresh("main")
	g.go("map")
	g.act("theme/0")
	await step(4)
	expect(not g.card_open,"closed map")
	await shot("road")
	g.act("stage/0")
	await step(4)
	expect(g.card_open,"card")
	await shot("card")
	g.act("green")
	while g.screen=="film":g.movie.tap(true)
	var r=g.room
	var h=r.hero
	var w=r.green
	p.d.ledger.scene4=true
	p.d.ledger.scene5=true
	await step(3)
	expect(p.weapons().is_empty() and p.stocked(0) and not p.stocked(1) and not p.stocked(3),"initial supply")
	p.d.ammo[3]=35
	p.d.weapon=3
	p.select_weapon()
	expect(p.d.weapon==-1 and p.d.ammo[3]==35,"old inventory locked without loss")
	h.position.x=283
	await step(57)
	var e=r.targets[0]
	expect(e.available and e.state!="drop","entry")
	h.position=Vector2(267,216)
	h.velocity=Vector2.ZERO
	await step(3)
	await shot("stairs")
	for i in 30:
		if e.state=="hop":break
		await step(1)
	expect(e.state=="hop","platform tracking")
	await step(12)
	await shot("jump")
	await step(25)
	expect(abs(e.ground-218)<2,"landed on step %s"%e.ground)
	h.position=Vector2(390,158)
	h.velocity=Vector2.ZERO
	await step(52)
	print("pursuit ",e.position," ",e.state," ",e.state_age," hero ",h.position," ",e.n-e.last_jump)
	await shot("roof")
	expect(abs(e.ground-159)<2,"roof pursuit %s"%e.ground)
	h.position=Vector2(462,159)
	await step(4)
	expect(p.d.ammo[0]==12,"star chest")
	h.position=Vector2(346,258)
	h.velocity=Vector2.ZERO
	await step(82)
	expect(abs(e.ground-260)<2,"downward pursuit")
	e.position=Vector2(385,260)
	e.ground=260
	e.set_state("idle")
	e.dir=-1
	var start=e.position.x
	expect(e.evade(),"roll allowed")
	for i in 12:
		await shot("dodge%02d"%i)
		await step(2)
	expect(abs(start-e.position.x-78)<5 and e.state!="roll","roll distance %s"%(start-e.position.x))
	expect(not e.evade() and e.cooldown>=3000 and e.cooldown<=5000,"roll cooldown")
	h.position.x=901
	await step(15)
	expect(h.position.x<=w.limit and h.position.x>=w.limit-4,"world right edge")
	h.position.x=0
	await step(15)
	expect(h.position.x>=w.left_edge and h.position.x<w.left_edge+22,"world left edge")
	e.hit(500,h.position.x,1)
	await step(50)
	expect(w.left_edge<0 and r.targets.size()==0,"unlocked")
	h.position=Vector2(848,258)
	w.next=2
	await step(25)
	await shot("water")
	h.position=Vector2(1450,258)
	w.next=3
	await step(25)
	await shot("terrace")
	r.smash(1510)
	await step(3)
	expect(w.secret,"hidden route")
	p.batching=true
	for i in 5:p.consume(0)
	p.flush_frame()
	p.join_write()
	expect(p.read_slot("main").ammo[0]==7,"batched ammo persisted")
	print("TOTAL ",tested," FAILED ",errors)
	g.mix.finish()
	OS.delay_msec(300)
	quit(int(errors>0))
