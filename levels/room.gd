extends "res://ui/paint.gd"
const Hero=preload("res://combat/hero.gd")
const Target=preload("res://actors/target.gd")
const JACK_WIDTH=49.0
const SHOP_WIDTH=4*JACK_WIDTH
var storefront=Node2D.new()
var stall=preload("res://levels/storefront.gd").new()
var hero
var profile
var mix
var camera=0
var n=0
var targets=[]
var fx=[]
var shots=[]
var coins=[]
var panel
var lift=-1
var flag_time=-1000
var near=false
var knock=-1
var phase=0
var active=true
var cracked={}
var door_zone
var god
var electric=false

func setup(owner_node):
	god=owner_node
	profile=god.p
	mix=god.mix
	for g in R.GROUNDS:
		var body=StaticBody2D.new()
		create_body(body,g)
		if g[3]==12:body.get_child(0).one_way_collision=true
	panel=AnimatableBody2D.new()
	create_body(panel,[500,260,55,9])
	panel.get_child(0).one_way_collision=true
	door_zone=Area2D.new()
	create_body(door_zone,[R.DOOR-47,175,94,90])
	door_zone.collision_layer=0
	door_zone.collision_mask=2
	var backdrop=Node2D.new()
	add_child(backdrop)
	backdrop.z_index=-2
	backdrop.draw.connect(func():
		for x in [-90,205,552,1140,1513]:
			backdrop.draw_texture(OAK,Vector2(x,0))
		backdrop.draw_texture(FENCE,Vector2.ZERO))
	storefront.z_index=-1
	storefront.position=Vector2(R.DOOR,260)
	storefront.scale=Vector2(SHOP_WIDTH/262.,.79)
	stall.position.y=-260
	storefront.add_child(stall)
	add_child(storefront)
	lesson_art()
	hero=Hero.new()
	add_child(hero)
	hero.setup(self)
	for i in R.DUMMIES.size():
		var enemy=Target.new()
		targets.append(enemy)
		add_child(enemy)
		enemy.setup(self,i,R.DUMMIES[i])
	if profile.d.flag:flag_time=-1000
	for x in R.CRATES:
		if profile.d.ledger.has("box%d"%x):spawn_coins(x,true)
	snap_camera()

func create_body(body,box):
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=Vector2(box[2],box[3])
	body.position=Vector2(box[0],box[1])+shape.shape.size*.5
	body.add_child(shape)
	add_child(body)

func snap_camera():
	camera=clampi(roundi(hero.position.x-205),0,1130)
	god.world_layer.offset.x=-camera*2

func on_screen(x):
	return x>=camera+14 and x<=camera+626

func danger(pos):
	if pos.x>=920 and pos.x<=990 and pos.y>=229:return "electric"
	return ""

func nearest(direction):
	if not direction:return null
	var pick=null
	var closest=100.
	for e in targets:
		if not e.available or e.state in ["flight","held","down"]:continue
		var delta=e.position-hero.position
		if delta.x*direction<0 or delta.y>=44*e.size_factor or delta.y< -14:continue
		if abs(delta.x)<=13+e.size_factor*11 and abs(delta.x)<closest:
			pick=e
			closest=abs(delta.x)
	return pick

func spark(pos,color,life):
	fx.append([pos,color,n,life])

func gold_flash(pos):
	spark(pos-Vector2(0,35),GOLD,350)

func spawn_coins(x,old=false):
	for j in 5:
		var key="coin%d.%d"%[x,j]
		if key not in profile.d.ledger:
			coins.append([Vector2(x,211 if x==670 else 259),j,key,n-(500 if old else 0),R.CRATES[x]/5])

func coin_pos(c):
	var f=clampf((n-c[3])/350.,0.,1.)
	var arc=sin(f*PI/.7)*32 if f<.7 else sin((f-.7)*PI/.3)*9
	return c[0]+Vector2(round((c[1]-2)*16*f),-10-round(arc))

func smash(x):
	if profile.claim("box%d"%x,0,2):
		cracked[x]=n
		spawn_coins(x)
		mix.cue("wood",1)
		spark(Vector2(x,190 if x==670 else 240),"ffad53",220)

func strike(dmg,seen,move):
	var count=0
	var loc=hero.position
	for x in R.CRATES:
		var a=x-loc.x
		if abs(a)<48 and a*hero.dir>=-10 and abs((212 if x==670 else 260)-loc.y)<37 and not profile.d.ledger.has("box%d"%x):
			smash(x)
	for e in targets:
		if not e.available or seen.has(e.id):continue
		var diff=e.position-loc
		var reach=58 if move in [6,13] else 45
		if move==191:
			if diff.y<5 or diff.y>78 or abs(diff.x)>24:continue
		elif abs(diff.x)>reach or (diff.x*hero.dir< -6 and move!=13) or diff.y>42*e.size_factor or diff.y< -22:continue
		if e.hit(dmg,loc.x,move):
			seen[e.id]=1
			count+=1
	return count

func projectile(w,pos,direction):
	shots.append([w,pos,direction,n])
	spark(pos+Vector2(8*direction,0),GOLD,90)

func projectiles():
	for s in shots.duplicate():
		var w=s[0]
		s[1].x+=s[2]*(5 if w in [0,1,4] else 9)
		var q=s[1]
		var spent=false
		var dmg=profile.stat(1) if w==5 else R.POWER[w]
		for x in R.CRATES:
			if not profile.d.ledger.has("box%d"%x) and abs(x-q.x)<17 and abs((191 if x==670 else 239)-q.y)<23:
				smash(x)
				spent=true
		for e in targets:
			if not e.available:continue
			if abs(e.position.x-q.x)<15 and q.y<e.position.y and q.y>e.position.y-50*e.size_factor:
				if w!=4:e.hit(dmg,q.x-s[2]*16,16+w)
				spent=true
				break
		if w==4 and spent:
			mix.cue("boom",1)
			spark(q,"ff8439",300)
			for e in targets:
				if (e.position-Vector2(0,30)).distance_to(q)<72:e.hit(dmg,q.x,20)
		if spent or not on_screen(q.x):shots.erase(s)

func pickup():
	var pos=hero.position
	for c in coins.duplicate():
		var d=coin_pos(c)-pos
		if n-c[3]>=350 and abs(d.x)<21 and d.y>=-54 and d.y<=3:
			if profile.claim(c[2],c[4]):
				coins.erase(c)
				spark(pos-Vector2(0,44),GOLD,150)
				mix.cue("coin",1)
	for a in R.PICKUPS:
		var key="pickup%d"%a[0]
		if key in profile.d.ledger:continue
		var y=212 if a[0] in [590,1240] else 260
		if abs(a[0]-pos.x)>20 or abs(pos.y-y)>28:continue
		if a[1]>=5:
			if hero.hp>=profile.stat(0):continue
			hero.hp=minf(profile.stat(0),hero.hp+R.FOOD[a[1]-5]*profile.stat(0))
			mix.cue("knock",2,1.7)
		else:
			profile.grant(a[1])
			mix.cue("clack",2)
		profile.claim(key)
		spark(pos-Vector2(0,20),MINT,350)
	if abs(pos.x-R.FLAG)<18 and not profile.d.flag:
		profile.d.flag=R.FLAG
		profile.save()
		flag_time=n
		mix.cue("coin",1,1.2)
	if abs(pos.x-670)<19 and pos.y<219 and not profile.d.ledger.has("secret"):profile.claim("secret")

func tap_door(pos):
	if near and hero.alive() and knock<0 and Rect2(R.DOOR-39-camera,170,78,95).has_point(pos):
		knock=n
		phase=0
		hero.interrupt()
		god.keys.release_all()
		return true
	return false

func tick(dt,keys):
	n+=dt
	if knock>=0:
		var m=n-knock
		if phase<2 and m>=[100,330][phase]:
			phase+=1
			mix.cue("knock",1)
		if m>=550 and phase==2:
			phase=3
			mix.cue("wood",3)
		hero.rig.pose(hero.h,profile.d.skins[hero.h],172,m,n)
		if m>=800:
			knock=-1
			god.go("shop")
		queue_redraw()
		return
	profile.d.run[0]+=dt
	if lift<0 and abs(hero.position.x-528)<30 and hero.is_on_floor():lift=n
	if lift>=0 and n-lift>=500:
		var t=(n-lift-500)%3400
		if t<dt or abs(t-1700)<dt/2:mix.cue("jet",3)
		var f=clampf((t%1700)/1300.,0,1)
		panel.position.y=264.5-47*(f if t<1700 else 1-f)
	hero.tick(n,dt,keys)
	near=door_zone.overlaps_body(hero) or (abs(hero.position.x-R.DOOR)<48 and hero.is_on_floor())
	if hero.death>=0:
		if n-hero.death>=850:god.go("lost")
	else:
		snap_camera()
		if hero.alive():pickup()
		projectiles()
		for e in targets:e.tick(n)
		if hero.position.y>=280 and danger(hero.position)!="" and not electric:
			electric=true
			mix.cue("alert",0)
		if hero.is_on_floor():electric=false
		if hero.position.x>=R.END and cleared():
			profile.finish()
			god.go("won")
	fx=fx.filter(func(a):return n-a[2]<a[3])
	queue_redraw()

func cleared():
	return targets.all(func(e):return not e.available)

func _draw():
	if not hero:return
	# Backdrop is rendered by the stage canvas in screen coordinates.
	for g in R.GROUNDS:
		if g[3]>12:deck(g[0],g[1],g[2],g[3])
		else:timber(g[0],g[1],g[2])
	for x in [20,838,1540]:
		rect(x,184,6,76,"45252a")
		rect(x+1,184,2,76,"a4592c")
		plate(x-5,169,16,20,"9d5532","362331")
		rect(x-3,172,12,13,GOLD)
		rect(x,173,6,10,TEXT)
	for j in range(7):
		rect(922+j*10,286+(j+n/80)%4,8,2,"56bbf7")
		if n%1300>700:stroke(924+j*10,287,929+j*10,277+(j+n/70)%7,MINT,2)
	plate(943,250,24,21,DARK,RED)
	mid("!",943,250,24,15,GOLD)
	signpost(65,210,0,-.14)
	signpost(316,179,1,.12)
	signpost(855,213,2,-.15)
	signpost(1598,219,0,-.13)
	lesson()
	draw_shop()
	timber(500,panel.position.y-4,55)
	for j in range(4):
		rect(507+j*13,panel.position.y+5,4,5,GOLD)

	flag(R.FLAG,260,n-flag_time if profile.d.flag else -1,n)
	if profile.d.flag and n-flag_time<800:mid("Kaydedildi",R.FLAG-34,161,84,11,MINT)
	for x in R.CRATES:
		if "box%d"%x in profile.d.ledger:continue
		var y=173 if x==670 else 221
		plate(x-20,y,40,39,"b35d38","4b2534",3)
		for i in 4:rect(x-16+i*9,y+4,6,31,"89412f")
		for j in [-1,1]:stroke(x-15*j,y+4,x+15*j,y+34,"f79c49",5)
		for i in [0,32]:
			rect(x-19,y+2+i,38,4,"ffb856")
			for q in [-16,14]:rect(x+q,y+3+i,2,2,"6f3f3a")
	for c in coins:
		var z=coin_pos(c)
		coin(z.x-6,z.y-7,n)
	for a in R.PICKUPS:
		if "pickup%d"%a[0] in profile.d.ledger:continue
		var y=(187 if a[0] in [590,1240] else 236)+roundi(sin(n*.005+a[0])*3)
		var x=a[0]
		if a[1]<5:
			pickup_art(a[1],Vector2(x,y+7),n)
		else:
			plate(x-7,y-6,15,14,["79de5f",RED,GOLD][a[1]-5],"452033",2)
			rect(x,y-10,2,5,"553444");rect(x+2,y-11,5,3,"5cd76c");rect(x-4,y-3,3,3,TEXT)
		if n%1200<250:sparkle(x+8,y-9)
	for s in shots:
		if s[0]<2:icon(s[0],s[1].x,s[1].y)
		else:
			rect(s[1].x-6,s[1].y-2,12,4,MINT if s[0]==5 else GOLD)
			rect(s[1].x-3,s[1].y-1,7,2,TEXT)
	for a in fx:
		var f=(n-a[2])/float(a[3])
		for j in 10:
			var q=a[0]+Vector2.from_angle(j*TAU/10)*f*(24+j%3*9)
			rect(q.x,q.y,4-2*f,4-2*f,a[1])
	for e in targets:
		if e.state=="wind" and not e.damage_done:
			var wx=clampf(e.position.x,camera+16,camera+624)
			var wy=e.ground-68*e.size_factor
			plate(wx-14,wy-17,28,20,DARK,RED)
			mid("!",wx-10,wy-18,20,15,GOLD)
			rect(wx-14,wy+3,28*e.state_age/R.TARGETS[e.type].wind,2,RED)
	var pos=hero.position
	if hero.revive>=0:
		for j in 18:
			var u=fmod((n-hero.revive)*.001+j*.08,1.)
			sparkle(pos.x+sin(u*9+j)*21,pos.y-u*76,MINT,2)
	if hero.charge>=0 and hero.h in [0,2]:
		var f=clampf((n-hero.charge)/(1200. if hero.h==0 else 550.),0,1)
		rect(pos.x-20,pos.y-62,40,4,DARK)
		rect(pos.x-20,pos.y-62,f*40,4,MINT if f>=1 else GOLD)
	if cleared():
		icon(13,R.END,211+sin(n*.006)*4,MINT)
		mid("ÇIKIŞ",R.END-25,178,50,12,MINT)

func pickup_art(id,at,ms):
	var spin=ms*.0029+id*1.13
	var width=cos(spin)
	var s=signf(width)*maxf(.15,absf(width))
	if id==0:
		draw_set_transform(at,spin*1.8,Vector2.ONE*.64)
	elif id==1:
		draw_set_transform(at,-.38,Vector2(s*.8,.8))
	else:
		draw_set_transform(at,-.15*s,Vector2(s,.96))
	if id>=2:
		var idx=14+id
		draw_texture_rect_region(Hero.Rig.CAST,Rect2(-40,-32,64,64),Rect2(idx%6*256,idx/6*256,256,256))
	elif id==1:
		rect(-16,-3,14,6,DEEP)
		rect(-15,-2,11,4,"ba5c35")
		rect(-5,-6,3,12,GOLD)
		rect(-2,-2,16,5,"778aa4")
		rect(-2,-2,18,2,TEXT)
	else:
		for j in 4:
			draw_set_transform(at,spin*1.8+PI*j*.5,Vector2.ONE*.68)
			draw_colored_polygon(PackedVector2Array([Vector2(-8,-3),Vector2(2,-18),Vector2(6,-16),Vector2(4,-5),Vector2(8,0)]),Color(DEEP))
			draw_colored_polygon(PackedVector2Array([Vector2(-5,-3),Vector2(3,-16),Vector2(1,-6),Vector2(5,0)]),Color("bddae9"))
			stroke(-5,-5,3,-16,TEXT,1)
		disc(0,0,5,DEEP)
		disc(0,0,2,GOLD)
	draw_set_transform(Vector2.ZERO)

func timber(x,y,w):
	rect(x,y,w,11,"30192a")
	rect(x+1,y+1,w-2,7,"8e4731")
	rect(x+2,y+1,w-4,2,"ffc177")
	for j in range(1,w-6,17):
		rect(x+j,y+1,1,8,"462635")
		rect(x+j+4,y+4,2,2,"58312c")
		rect(x+j+5,y+7,7,1,"cf7941")

# Signs are part of the scenery, shared by every training ground.
func post(x,y,base,tilt):
	var top=Vector2(x,y)
	var root=Vector2(x+tilt,base)
	for layer in [[0,9,"28191a"],[0,6,"77402b"],[-1,3,"af6d37"],[-2,1,"da9450"]]:
		var d=Vector2(layer[0],0)
		draw_line(top+d,root+d,Color(layer[2]),layer[1])
	var joint=top.lerp(root,.36)
	for j in 3:stroke(joint.x-4,joint.y+j*2,joint.x+4,joint.y+j*2-1,"583122" if j!=1 else "d7954e",1)

func signpost(x,y,symbol,angle):
	post(x,y-21,260,-5 if angle>0 else 6)
	board(x,y-19,49,35,angle)
	draw_set_transform(Vector2(x,y-19),angle)
	if symbol==1:
		disc(0,0,12,"713622")
		disc(0,0,10,"fdda59")
		disc(0,0,8,"c78129")
		rect(-2,-7,4,14,"ffea82")
		rect(-5,-4,10,2,"ffea82")
		rect(-5,3,10,2,"ffea82")
	else:
		if symbol==2:draw_set_transform(Vector2(x,y-19),angle-PI/2)
		var path=PackedVector2Array([Vector2(-15,-5),Vector2(1,-5),Vector2(1,-12),Vector2(16,0),Vector2(1,12),Vector2(1,5),Vector2(-15,5)])
		draw_colored_polygon(path,Color("ad2925"))
		rect(-14,-4,17,1,"e15429")
		for j in [0,3,9]:rect(j-14,5,1,2+j%3,"a93523")
	draw_set_transform(Vector2.ZERO)

func lesson_art():
	# Static miniatures use the actual skeleton. They do not run an AI or collision step.
	for i in 4:
		var x=1060-102+i*68
		for j in 2:
			var figure=Hero.Rig.new()
			add_child(figure)
			var held=i in [1,2]
			figure.position=Vector2(x+(1 if j else -1)*(11 if not held else 9),131-(6 if j and held else 0))
			figure.scale=Vector2(-.54 if j else .54,.54)
			if i==3 and j:
				figure.rotation=.76
				figure.position+=Vector2(1,-5)
			figure.pose(4 if j else profile.d.hero,0,([0,35,35,42] if j else [0,34,36,38])[i],70,630)

func lesson():
	var x=1060
	post(x-58,105,260,2)
	post(x+106,105,260,-1)
	board(x,124,280,64,-.018)
	var stage=3 if hero.grip and hero.released else (2 if hero.grip else (1 if hero.contact>=0 else 0))
	for i in 4:
		var u=x-102+i*68
		if stage==i:
			rect(u-24,149,48,2,"ffe483")
			rect(u-19,151,34,1,"f8c842")
		if i<3:
			var dx=u+34
			disc(dx,117,10,"714023")
			rect(dx-6,115,8,4,TEXT)
			for j in 6:rect(dx+j,111+j,1,12-2*j,TEXT)
		var word=["Basılı tut","Kavra","Bırak","Yön seç"][i]
		mid(word,u-30,134,60,10,"361e1a")
		if stage==i:mid(word,u-30,133,60,10,"fff3ae")

func draw_shop():
	var x=R.DOOR
	stall.queue_redraw()
	if near and knock<0:
		plate(x-59,97,118,24,DARK,MINT)
		mid("Kapıya dokun",x-59,101,118,11,MINT)
