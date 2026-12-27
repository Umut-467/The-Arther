extends RefCounted
const R=preload("res://data/rules.gd")
var g
var p
var count=0
var failures=0
var tree
var evidence="user://qa/screens/"

func frames(num):
	for i in num:await tree.physics_frame

func check(ok,what):
	count+=1
	if not ok:
		failures+=1
		print("FAIL ",what)
	else:print("OK ",what)

func run(game):
	g=game
	tree=g.get_tree()
	p=g.p
	seed(153)
	await frames(4)
	if "--capture" in OS.get_cmdline_user_args():
		RenderingServer.render_loop_enabled=false
		await capture()
		RenderingServer.render_loop_enabled=true
	else:await verify()
	print("TOTAL %d FAILED %d"%[count,failures])
	g.mix.finish()
	OS.delay_msec(260)
	g.set_physics_process(false)
	await tree.create_timer(.22).timeout
	tree.quit(1 if failures>0 else 0)

func snap(file):
	if OS.has_environment("ARTHER_EVIDENCE"):evidence=OS.get_environment("ARTHER_EVIDENCE")+"/"
	DirAccess.make_dir_recursive_absolute(evidence)
	await frames(3)
	RenderingServer.render_loop_enabled=true
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled=false
	var im=g.get_viewport().get_texture().get_image()
	check(im.save_png(evidence+file+".png")==OK,"capture "+file)

func capture():
	if "--poses" in OS.get_cmdline_user_args():
		await poses()
		return
	if "--detail" in OS.get_cmdline_user_args():
		g.has_main=false
		await snap("01_Giris")
		p.fresh("test")
		g.go("characters")
		g.act("hero/2")
		await snap("04_Kadro")
		g.act("hero/0")
		g.enter_room()
		await frames(9)
		await snap("05_Oda")
		await dimensions()
		g.room.hero.position.x=445
		await snap("06_Kapi")
		g.go("shop")
		await snap("07_Bob")
		await guns()
		p.fresh("test")
		g.enter_room()
		await frames(9)
		var player=g.room.hero
		player.position.x=1018
		await snap("17_Muhafizlar")
		player.position.x=1051
		await snap("19_Uyari")
		key(1)
		await frames(31)
		await snap("08_Tutus")
		g.go("gallery")
		g.sketch=62
		await snap("20_Kamera")
		return
	g.has_main=false
	g.has_cheat=false
	await snap("01_Giris")
	p.fresh("test")
	g.go("map")
	await snap("02_Harita")
	g.act("theme/6")
	await snap("03_Etap")
	g.go("characters")
	g.act("hero/2")
	await snap("04_Kadro")
	g.act("skill")
	await snap("15_Yetenek")
	g.go("characters")
	g.act("hero/0")
	g.enter_room()
	await frames(10)
	await snap("05_Oda")
	var h=g.room.hero
	h.position.x=438
	await snap("06_Kapi")
	g.go("shop")
	await snap("07_Bob")
	g.age=1200
	g.opened=g.now-1200
	await snap("16_Uyku")
	g.point(34,Vector2(488,265),true)
	g.point(34,Vector2(488,265),false)
	g.point(34,Vector2(488,265),true)
	g.point(34,Vector2(488,265),false)
	check(p.d.potion and p.d.gold==11600,"shop touch on potion + double payment lock")
	await frames(23)
	await snap("33_Dolu")
	g.point(34,Vector2(554,313),true)
	g.point(34,Vector2(554,313),false)
	await frames(17)
	check(g.screen=="play","shop counter exit touch")
	g.go("play")
	h.position.x=1018
	await snap("17_Muhafizlar")
	h.position.x=1051
	await snap("19_Uyari")
	h.position.x=1049
	g.keys.set_key(0,1,true)
	await frames(28)
	await snap("08_Tutus")
	g.go("pause")
	await snap("09_Duraklat")
	g.go("play")
	h.interrupt()
	h.position.x=1170
	g.keys.set_key(0,0,true)
	await frames(34)
	await snap("18_TutusSol")
	g.go("map")
	g.act("dialogue")
	await frames(195)
	await snap("10_Diyalog")
	g.go("gallery")
	g.sketch=62
	await snap("20_Kamera")
	await frames(49)
	await snap("11_Fotograf")
	g.go("settings")
	await snap("12_Ayarlar")
	g.go("badges")
	await snap("13_Basarim")
	await victory()
	if g.screen=="won":await snap("14_Sonuc")
	await guns()
	g.go("title")
	g.go("developer")
	g.act("jack")
	g.act("pose/7")
	await frames(6)
	await snap("32_Jack")

func guns():
	for w in [3,2,4]:
		p.fresh("test")
		p.grant(w)
		g.enter_room()
		await frames(7)
		var h=g.room.hero
		h.position.x=233
		key(4)
		await frames(9 if w!=4 else 14)
		key(4,false)
		await snap(["","","29_Tabanca","28_Tufek","30_Bazuka"][w])
		check(h.display==w,"shown weapon "+str(w))
		if w==3:
			key(0)
			key(3)
			await frames(11)
			await snap("31_HavaSol")
			check(h.dir==-1 and h.rig.gun==w and not h.is_on_floor(),"left jump with rifle")
			key(3,false)
			key(0,false)

func key(i,pressed=true):
	g.keys.set_key(i+100,i,pressed)

func touch(i,code,pressed):
	var e=InputEventScreenTouch.new()
	e.index=i
	e.position=g.keys.CENTERS[code]*2
	e.pressed=pressed
	g._input(e)

func verify():
	if "--reopen" in OS.get_cmdline_user_args():
		var loaded=p.read_slot("test")
		check(loaded.hero==2 and loaded.skins[2]==1 and loaded.gold==11850 and loaded.up[2][0]==1,"restart test costume and upgrades")
		g.resume("main")
		await frames(6)
		check(g.screen=="play" and abs(g.room.hero.position.x-775)<2,"restart flag")
		check(p.d.gold==300 and p.d.ammo[0]==11 and p.d.ammo[3]==35 and p.d.spent==700 and not p.d.potion,"restart ledger "+str([p.d.gold,p.d.ammo,p.d.spent,p.d.potion]))
		return
	var total=0
	for a in R.LEVELS:total+=a.size()
	check(total==29 and R.SHOPS.size()==13 and R.moves.size()==127,"route & motion database")
	check(p.fresh("main"),"write clean slot")
	g.go("map")
	await frames(3)
	check(p.d.heroes==[0] and p.d.hero==0 and p.d.gold==0,"main starts Jack")
	g.act("hero/1")
	check(p.d.hero==0,"locked hero")
	check(p.buy(5,1000)=="Altın yetersiz" and p.d.spent==0,"insufficient balance")
	p.claim("once",500,2)
	check(not p.claim("once",500,2) and p.d.counts==[0,500,1,0] and p.d.badges.has("1-500"),"unique badges")
	p.buy(5,1500)
	p.buy(0,1600)
	check(p.d.gold==380 and p.d.heart and p.d.ammo[0]==0,"double tap")
	check(p.buy(5,3000)=="Yuva dolu","heart cap")
	var original=p.read_slot("main")
	p.cheat(0)
	p.cheat(2)
	p.cheat(3)
	p.claim("gold",12000,0)
	check(p.d.immune and p.d.infinite and p.d.badges.is_empty() and p.read_slot("main")==original,"separate cheats")
	p.fresh("test")
	p.d.gold=38000
	for h in 4:
		for i in 5:
			for j in 4:p.upgrade(h,i,1000*(1+j+4*i+h*20))
	check(p.d.spent==38000 and p.d.gold==0 and p.d.up[3]==[4,4,4,4,4],"all 80 upgrades, price 38000")
	check(p.stat(1)*2+p.stat(2)+p.stat(3)==100 and p.stat(4)==75,"max Jack")
	var a=p.read_slot("test")
	var temp=FileAccess.open(p.path("test")+".tmp",FileAccess.WRITE)
	temp.store_string("{")
	temp.close()
	check(p.read_slot("test")==a,"torn temp ignored")
	p.d.gold=42
	p.save()
	DirAccess.rename_absolute(p.path("test"),p.path("test")+".tmp")
	check(p.open("test") and p.d.gold==42 and p.save(),"verified temporary recovery")
	var f=FileAccess.open(p.path("test"),FileAccess.WRITE)
	f.store_string("bad")
	f.close()
	check(p.open("test") and p.d.gold==42,"backup recovery")
	p.fresh("test")
	for w in 5:
		p.grant(w)
		p.grant(w)
	check(p.d.ammo==[24,20,40,70,8] and p.d.weapon==0,"weapon stacks")
	p.d.ammo[0]=1
	p.consume(0)
	check(p.d.weapon==1 and p.weapons()==[1,2,3,4],"depleted weapon skipped")
	p.d.hero=0
	g.enter_room()
	await frames(5)
	var h=g.room.hero
	check(h.is_on_floor(),"initial grounded")
	check(h.choose(249)==1 and h.choose(250)==1 and h.choose(1199)==1 and h.choose(1200)==6,"Jack thresholds")
	var old=p.d.ammo.duplicate()
	for j in 4:
		key(2)
		key(2,false)
		await frames([9,13,18,30][j])
	check(R.ms(1)+R.ms(2)+R.ms(3)+R.ms(4)==1200 and R.ms(188)==1200,"1200 ms animation totals")
	check(h.recent==[1,2,3,4] and old==p.d.ammo,"Jack combo + ammo "+str(h.recent))
	await frames(30)
	key(2)
	await frames(15)
	check(h.rig.mode!=188,"charge before threshold")
	await frames(1)
	check(h.rig.mode==188,"charge at 250")
	await frames(57)
	key(2,false)
	await frames(1)
	check(h.move_id==6,"charged release")
	await frames(30)
	g.cycle()
	var current=p.d.weapon
	touch(7,1,true)
	touch(9,3,true)
	touch(5,4,true)
	await frames(8)
	check(h.position.x>125 and h.position.y<245 and p.d.ammo[current]==old[current]-1 and g.room.shots.size()==1,"three touch jump run fire")
	for i in [[7,1],[9,3],[5,4]]:touch(i[0],i[1],false)
	await frames(61)
	check(h.display<0,"weapon hidden after second")
	h.idle=h.n
	await frames(294)
	check(h.joke<0,"idle 4900")
	await frames(6)
	check(h.joke>=0,"idle 5000")
	key(0)
	await frames(1)
	check(h.joke<0,"idle interrupted")
	g.focus_lost()
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	var n=g.room.n
	await frames(15)
	check(not g.keys.down.has(true) and g.screen=="pause" and g.room.n==n,"focus clears inputs & clock")
	g.go("play")
	h.damage(10)
	h.damage(10)
	check(h.hp==90,"650 ms guard")
	p.d.heart=true
	h.use_heart()
	p.d.heart=true
	h.use_heart()
	check(h.hp==100 and p.d.heart and p.d.used[5]==1,"heart consumes once")
	var e=g.room.targets[0]
	var b=g.room.targets[1]
	e.play_joke(62,b)
	e.hit(1,h.position.x,1)
	check(e.comedy==0 and b.comedy==0 and b.partner==null,"paired sketch interrupted")
	var big=g.room.targets[2]
	check(not big.grabbable(),"heavy cannot grab")
	for v in [20,20,25,35]:big.hit(v,1000,1)
	check(is_equal_approx(big.hp,15.),"front armour fractions")
	big.hit(20,1000,1)
	check(not big.available,"fifth frontal hit")
	g.go("map")
	g.act("dialogue")
	await frames(17)
	check(g.cards.shown<g.cards.line.length() and g.cards.shown>0,"dialogue in progress")
	await frames(30)
	check(g.cards.shown==g.cards.line.length() and g.cards.mouth==0 and not g.mix.voice.playing,"dialogue complete after 700 ms")
	g.cards.close()
	g.act("dialogue")
	await frames(18)
	g.cards.tap()
	check(g.cards.shown==g.cards.line.length() and g.cards.mouth==0 and not g.mix.voice.playing,"card finish & silence")
	await frames(181)
	g.cards.tap(true)
	check(g.screen=="dialogue" and g.cards.visible_skip,"first hidden skip only reveals")
	g.cards.tap(true)
	g.cards.tap(true)
	check(g.screen=="map" and g.cards.done,"skip final state")
	g.act("dialogue")
	for j in 3:
		g.cards.tap()
		g.cards.tap()
		await frames(8)
	check(g.screen=="map","manual dialogue end")
	for char_id in 4:
		p.fresh("test")
		p.d.hero=char_id
		p.d.skins[char_id]=1
		g.enter_room()
		await frames(5)
		h=g.room.hero
		check(h.rig.alt==1 and h.hp==R.STATS[char_id][0][0],"skin and hp "+str(char_id))
		if char_id==1:
			key(4)
			await frames(107)
			key(4,false)
			check(h.reload_at>=0 and h.mag==0,"Track automatic fire and reload "+str(h.mag))
			await frames(55)
			check(h.display==5 and h.n-h.last_shot>=950 and h.n-h.last_shot<1000,"Track visible before 1000 ms "+str(h.n-h.last_shot))
			await frames(2)
			check(h.display<0 and h.mag==0,"Track hidden during reload")
			key(2)
			key(2,false)
			await frames(3)
			check(h.move_id==7 and h.reload_at>=0,"Track punch during refill")
			await frames(25)
			check(h.mag==0,"Track reload still pending "+str(h.n-h.last_shot))
			await frames(3)
			check(h.mag==10 and h.reload_at<0,"Track refill ends")
		elif char_id==2:
			key(2)
			await frames(34)
			key(2,false)
			await frames(2)
			check(h.move_id==13,"Mena special")
			await frames(45)
		elif char_id==3:
			key(3)
			await frames(18)
			check(h.jet>=0 and h.position.y<200,"Rossa jet "+str([h.jet,h.position]))
			await frames(80)
			check(h.jet<0,"jet limit")
			key(3,false)
			await frames(60)
		e=g.room.targets[0]
		for j in 3:
			p.options.range=j
			for direction in [-1,1]:
				h.position=Vector2(1256,259)
				h.velocity=Vector2.ZERO
				h.interrupt()
				e.position=Vector2(1280,260)
				e.ground=260
				e.available=true
				e.hp=100
				e.set_state("idle")
				await frames(3)
				key(1)
				await frames(20)
				var early=h.grip==null
				await frames(12)
				var held=h.grip==e and h.toss<0
				key(1,false)
				await frames(1)
				var side=0 if direction<0 else 1
				key(side)
				await frames(1)
				key(side,false)
				await frames(10)
				var launched=e.state=="flight"
				var ox=e.origin.x
				await frames(34)
				check(early and held and launched and abs(e.position.x-ox-direction*R.HEIGHT*R.THROW[j])<1,"throw %d / %d / %d"%[char_id,j,direction])
	p.fresh("test")
	g.enter_room()
	await frames(4)
	h=g.room.hero
	h.position.x=1056
	key(1)
	await frames(40)
	h.damage(5)
	check(h.grip==null and g.room.targets[0].state=="rest","damage releases")
	key(1,false)
	h.position.x=527
	await frames(65)
	check(g.room.panel.position.y<260 and h.position.y<258,"panel carries player "+str([g.room.panel.position,h.position]))
	h.position=Vector2(950,259)
	await frames(40)
	check(h.hp==75 and h.position.x<920,"pit returns safely "+str([h.hp,h.position]))
	await victory()
	await flow()
	await wardrobe()
	g.go("developer")
	var saved=p.d.duplicate(true)
	g.act("jack")
	var all_ids={}
	for j in g.ui.Rig.Motion.GALLERY.size():
		await frames(4)
		var id=g.ui.Rig.Motion.GALLERY[g.jack_index]
		all_ids[id]=g.ui.pool[0].kind
		g.act("pose/1")
	check(g.jack_index==0 and all_ids.size()==28 and all_ids.values().all(func(v):return v==0),"Jack 28 previews")
	g.back()
	check(g.screen=="developer" and saved==p.d,"preview exit and profile")

func victory():
	p.fresh("test")
	g.enter_room()
	await frames(6)
	var h=g.room.hero
	key(1)
	await frames(275)
	key(3)
	await frames(54)
	key(3,false)
	key(1,false)
	await frames(4)
	check(h.hp==100 and p.d.flag==775 and p.d.ammo[3]==35,"jump to rifle "+str([h.position,p.d.ammo]))
	for i in 5:
		if p.d.weapon==3:break
		g.cycle()
	key(4)
	await frames(230)
	key(4,false)
	check(g.room.cleared() and p.d.run[1]==3,"clear all three "+str([p.d.run,p.d.ammo,h.position]))
	key(1)
	await frames(237)
	key(1,false)
	check(g.screen=="won" and p.read_slot("test").won and R.LAB in p.d.done,"walk to exit "+str([g.screen,h.position]))

func wardrobe():
	var main=p.read_slot("main")
	p.fresh("test")
	g.go("characters")
	g.act("hero/2")
	g.act("skin")
	await frames(3)
	check(p.stat(0)==110 and p.d.skins[2]==1,"costume does not modify health")
	var before=p.d.duplicate(true)
	g.act("skill")
	await frames(62)
	g.back()
	check(g.selected==2 and g.screen=="characters" and p.d==before,"preview preserves choice and money")
	g.act("upgrade")
	g.act("upgrade")
	check(p.stat(0)==125 and p.d.gold==11850 and p.d.spent==150,"upgrade double tap")
	check(main==p.read_slot("main"),"test does not alter main")

func flow():
	p.fresh("main")
	g.enter_room()
	await frames(6)
	var h=g.room.hero
	key(1)
	await frames(50)
	key(1,false)
	check(p.d.ammo[0]==12,"automatic star pickup")
	key(2)
	key(2,false)
	await frames(30)
	key(1)
	await frames(72)
	key(1,false)
	check(p.d.gold==1000 and p.d.run[4]==1,"crate collected "+str([p.d.gold,h.position]))
	var room=g.room
	check(room.near and g.screen=="play","door proximity only")
	g.point(3,Vector2(R.DOOR-room.camera,200),true)
	await frames(25)
	check(room.phase==2 and g.screen=="play","knock twice")
	await frames(25)
	check(g.screen=="shop","shop after 800")
	g.act("buy/6")
	g.act("buy/6")
	await frames(24)
	g.act("buy/3")
	await frames(25)
	g.act("buy/6")
	check(p.d.potion and p.d.gold==300 and p.d.ammo[3]==35,"potion limit & rifle purchase")
	g.act("exit")
	await frames(17)
	check(g.screen=="play","shop exit")
	key(4)
	await frames(8)
	key(4,false)
	key(1)
	await frames(120)
	key(1,false)
	check(p.d.flag==775 and p.d.ammo[0]==11,"checkpoint + fired "+str([p.d.flag,h.position,p.d.ammo]))
	var e=room.targets[0]
	e.hp=17.
	h.damage(500)
	check(h.revive>=0 and not p.read_slot("main").potion,"instant potion commit")
	await frames(44)
	check(h.hp>0 and h.hp<100 and not h.alive(),"revive animation")
	await frames(48)
	check(h.hp==100 and e.hp==17 and g.screen=="play","revive keeps battle")
	h.damage(500)
	await frames(54)
	check(g.screen=="lost" and p.d.gold==300,"defeat no fine")
	g.act("room")
	await frames(5)
	check(g.room.hero.position.x==775 and p.d.gold==300 and not p.d.potion and p.d.ammo[0]==11,"checkpoint retry balance")
	g.go("title")
	g.act("continue")
	await frames(6)
	check(g.room.hero.position.x==775 and p.d.spent==700 and not p.d.potion,"continue restores durable state")


func pose_shot(label,mode):
	RenderingServer.render_loop_enabled=true
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled=false
	var h=g.room.hero
	var pos=Vector2i(roundi((h.position.x-g.room.camera)*2),roundi(h.position.y*2))
	var img=g.get_viewport().get_texture().get_image().get_region(Rect2i(pos-Vector2i(110,165),Vector2i(220,180)))
	check(img.save_png(evidence+label+".png")==OK and h.rig.mode==mode,label+" mode "+str(h.rig.mode))

func poses():
	p.fresh("test")
	g.enter_room()
	await frames(12)
	await snap("21_Gard")
	await dimensions()
	for side in [1,0]:
		p.fresh("test")
		g.enter_room()
		var h=g.room.hero
		h.position.x=146
		h.dir=side*2-1
		var tag="sag_" if side else "sol_"
		await frames(14)
		await pose_shot(tag+"01_Gard",0)
		key(side)
		await frames(8)
		await pose_shot(tag+"02_Kosu",0)
		key(side,false)
		key(3)
		await frames(16)
		await pose_shot(tag+"03_Sicrama",0)
		key(3,false)
		await frames(51)
		for j in 4:
			key(2)
			key(2,false)
			await frames([7,13,17,17][j])
			await pose_shot(tag+str(j+4).pad_zeros(2)+"_Kombo",j+1)
			check(h.rig.phase==1,"active contact "+tag+str(j+1))
			if j==2:await frames(4)
		await frames(26)
		key(2)
		await frames(73)
		await pose_shot(tag+"08_Sarj",188)
		key(2,false)
		await frames(7)
		await pose_shot(tag+"09_Enerji",6)
		await frames(29)
		h.damage(8)
		await frames(5)
		await pose_shot(tag+"10_Darbe",26)
	# Artificially set up both ends of the camera for the silhouette check.
	for side in [0,1]:
		p.fresh("test")
		g.enter_room()
		await frames(8)
		var h=g.room.hero
		h.position.x=78 if not side else 1680
		var target=g.room.targets[2]
		target.position.x=38 if not side else 1720
		target.dir=1 if not side else -1
		await frames(6)
		await snap("22_Sol" if not side else "23_Sag")
		check(target.state=="wind" and abs(target.position.x-g.room.camera-320)<288,"edge alert "+str(side))
	for who in [1,2,3]:
		p.fresh("test")
		p.d.hero=who
		g.enter_room()
		await frames(8)
		if who==1:key(4)
		if who==3:key(3)
		await frames(14)
		await snap(["","24_Track","25_Mena","26_Rossa"][who])
		if who==3:
			key(0)
			await snap("27_RossaSol")
	g.go("map")
	await frames(4)
	for size in [Vector2i(1600,720),Vector2i(1024,768)]:
		tree.root.size=size
		await frames(6)
		var transform=tree.root.get_final_transform()
		var span=transform*Rect2(Vector2.ZERO,Vector2(1280,720))
		check(absf(span.size.aspect()-16./9)<.01 and span.position.x>=-.1 and span.position.y>=-.1 and span.end.x<=size.x+.1 and span.end.y<=size.y+.1,"fit "+str(size)+" "+str(span))

func dimensions():
	var base=ColorRect.new()
	base.color=Color.MAGENTA
	base.position=Vector2(230,100)
	base.size=Vector2(180,120)
	g.ui.add_child(base)
	var jack=g.room.hero.Rig.new()
	base.add_child(jack)
	jack.position=Vector2(90,90)
	jack.pose(0,0,0,0,250)
	await frames(3)
	RenderingServer.render_loop_enabled=true
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled=false
	var im=g.get_viewport().get_texture().get_image()
	var lx=10000
	var rx=0
	for x in range(470,810):
		for y in range(210,425):
			if not im.get_pixel(x,y).is_equal_approx(Color.MAGENTA):
				lx=mini(lx,x)
				rx=maxi(rx,x)
	var width=rx-lx+1
	var building=roundi(g.room.storefront.scale.x*262*2)
	check(abs(building-width*4)<=4,"Jack/BOB px "+str([width,building]))
	base.queue_free()
