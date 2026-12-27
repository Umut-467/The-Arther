extends SceneTree
const Rig=preload("res://actors/rig.gd")
var view
func _initialize():run.call_deferred()
func snapshot(file):
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var image=view.get_texture().get_image()
	if image.get_used_rect().size.x<50 or image.save_png("res://art/"+file+".png")!=OK:
		push_error(file)
		quit(1)
	return image
func figure(base,h,x,y,m,age=0):
	var a=Rig.new()
	base.add_child(a)
	a.baking=true
	a.position=Vector2(x,y)
	a.pose(h,0,m,age,age+160)
	return a
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.p.folder="user://qa/atlas/"
	DirAccess.make_dir_recursive_absolute(game.p.folder)
	game.p.fresh("test")
	view=SubViewport.new()
	view.size=Vector2i(2200,880)
	view.transparent_bg=true
	view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(view)
	for level in range(1,4):
		game.p.select_level("1-"+str(level))
		game.enter_room()
		while game.screen=="film":game.movie.tap(true)
		var r=game.room
		var group=Node2D.new()
		view.add_child(group)
		group.scale=Vector2.ONE*2.2
		for a in [r.green.decor,r.backdrop,r.scenery]:
			a.set_process(false)
			a.reparent(group,false)
			a.show()
		r.green.decor.baked=false
		r.green.decor.queue_redraw()
		for fan in r.green.decor.wheels:fan.hide()
		for i in 3:
			group.position.x=-2200*i
			await snapshot("village%d%d"%[level,i])
		group.free()
		game.dispose_room()
		await process_frame
	var stage=Node2D.new()
	view.add_child(stage)
	view.size=Vector2i(900,840)
	stage.scale=Vector2.ONE*3
	for k in 4:
		for i in 4:
			for j in 2:
				var held=i in [1,2]
				var a=figure(stage,4 if j else k,48+i*68+(1 if j else -1)*(9 if held else 11),70*k+54-(6 if j and held else 0),([0,35,35,42] if j else [0,34,36,38])[i],70)
				a.scale=Vector2(-.54 if j else .54,.54)
				if i==3 and j:
					a.rotation=.76
					a.position+=Vector2(1,-5)
	await snapshot("v2lesson")
	stage.free()
	stage=Node2D.new()
	view.add_child(stage)
	view.size=Vector2i(3456,496)
	stage.scale=Vector2.ONE*4
	for j in 2:
		for i in 12:
			var a=figure(stage,0,i*72+32,j*62+58,0,i*100)
			if j:a.walk=i*55
	var jack=await snapshot("jackSteps")
	var height=jack.get_region(Rect2i(0,0,288,248)).get_used_rect().size.y/4.
	stage.free()
	stage=Node2D.new()
	view.add_child(stage)
	view.size=Vector2i(3456,744)
	stage.scale=Vector2.ONE*4
	for j in 3:
		for i in 12:
			var a=figure(stage,5 if j==2 else 4,i*72+32,j*62+58,0,i*136)
			a.village="ABC"[j]
			if i>=4:a.walk=(i-4)*80
	var guards=await snapshot("march")
	for j in 3:
		var gh=guards.get_region(Rect2i(0,j*248,288,248)).get_used_rect().size.y/4.
		print("V2_HEIGHT ",[j,height,gh,gh*Rig.R.TARGETS["ABC"[j]].size/height])
	stage.free()
	stage=Node2D.new()
	view.add_child(stage)
	stage.scale=Vector2.ONE*3
	view.size=Vector2i(3096,612)
	for j in 3:
		for i in 12:
			var a=figure(stage,5 if j==2 else 4,i*86+33,j*68+61,83 if i<=8 else 82,90*i)
			a.village="ABC"[j]
			a.draw_back=i/8.
			a.phase=1
			a.lower=i==11
	await snapshot("strikes")
	stage.free()
	stage=Node2D.new()
	view.add_child(stage)
	stage.scale=Vector2.ONE*3
	view.size=Vector2i(1296,192)
	for j in 6:
		var a=figure(stage,6,36+72*j,58 if j<5 else 32,0,0)
		if j==5:a.portrait=true
		else:
			a.acting="rest"
			a.walk=j*80
	await snapshot("neighbours")
	game.mix.finish()
	OS.delay_msec(280)
	quit()
