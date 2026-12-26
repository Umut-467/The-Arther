extends "res://ui/paint.gd"
const Hero=preload("res://combat/hero.gd")
const Target=preload("res://actors/target.gd")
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
	camera=clampi(roundi(hero.position.x-221),0,1130)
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
	for x in [-90,205,552,1140,1513]:
		draw_texture(OAK,Vector2(x,0))
	draw_texture(FENCE,Vector2.ZERO)
	for g in R.GROUNDS:
		if g[3]>12:deck(g[0],g[1],g[2],g[3])
		else:timber(g[0],g[1],g[2])
	timber(500,panel.position.y-4,55)
	for j in range(4):
		rect(507+j*13,panel.position.y+5,4,5,GOLD)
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
	lesson()
	draw_shop()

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
			plate(x-15,y-12,31,24,"13233d","7ababc")
			icon(a[1],x,y)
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

func timber(x,y,w):
	rect(x,y,w,11,"30192a")
	rect(x+1,y+1,w-2,7,"8e4731")
	rect(x+2,y+1,w-4,2,"ffc177")
	for j in range(1,w-6,17):
		rect(x+j,y+1,1,8,"462635")
		rect(x+j+4,y+4,2,2,"58312c")
		rect(x+j+5,y+7,7,1,"cf7941")

func lesson():
	var x=1060
	for j in [x-89,x+92]:
		rect(j,117,8,142,"492529")
		rect(j+1,117,4,142,"96552d")
	plate(x-128,93,256,63,"a15e2b","3b2022")
	rect(x-125,96,250,3,"e79743")
	rect(x-125,151,250,2,"643522")
	for i in range(34):
		rect(x-120+(i*67)%218,102+i*7%45,8+i%11,1,"7a392943")
	var stage=3 if hero.grip and hero.released else (2 if hero.grip else (1 if hero.contact>=0 else 0))
	for i in 4:
		var u=x-95+i*63
		var ink=GOLD if stage==i else TEXT
		disc(u,117,16,"5c3523")
		if i==3:
			icon(12,u-7,117,ink)
			icon(13,u+7,117,ink)
		elif i==2:
			icon(14,u,117,ink)
		else:icon(13 if i==0 else 15,u,117,ink)
		if i<3:label("›",u+26,104,16,TEXT)
		mid(["Basılı tut","Kavra","Bırak","Yön seç"][i],u-30,135,60,10,ink)

func draw_shop():
	var x=R.DOOR
	rect(x-63,158,126,102,"502831")
	rect(x-58,161,116,98,"ffca81")
	for j in [-58,-39,36,54]:
		rect(x+j,163,6,94,"79382c")
		rect(x+j,165,2,90,"bf6a3b")
	for j in [-51,43]:
		plate(x+j,196,11,31,"ffc456","422031")
		rect(x+j+2,198,3,27,TEXT)
	for j in 6:
		rect(x-68+j*7,158-j*7,136-j*14,8,"402036")
		for k in range(-66+j*7,56-j*7,12):
			rect(x+k,158-j*7,11,6,"9a3131")
			rect(x+k,158-j*7,10,2,"f77845")
	rect(x-72,164,144,5,"4f2228")
	rect(x-49,164,98,96,"ab5741")
	plate(x-28,184,57,76,"402744",GOLD if near else "2b2038")
	rect(x-22,190,45,69,"120f27" if knock>=0 and phase==3 else "74353b")
	rect(x-13,198,26,22,"ffc467")
	rect(x-1,198,3,22,"58303a");rect(x-13,207,26,3,"58303a")
	rect(x+13,230,6,6,GOLD)
	plate(x-44,139,88,30,DARK,GOLD)
	mid("BOB",x-44,142,88,17,GOLD)
	for j in 10:
		rect(x-55+j*11,167,11,15,TEXT if j%2 else RED)
		rect(x-54+j*11,182,9,3,"ed9d79" if j%2 else "a3344b")
	if near and knock<0:
		plate(x-59,95,118,24,DARK,MINT)
		mid("Kapıya dokun",x-59,99,118,11,MINT)

