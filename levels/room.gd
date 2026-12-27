extends "res://levels/scenery.gd"
var shop_state=-1
var lesson_state=-1
var last_render=-1
var instruction=preload("res://levels/instruction.gd").new()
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

var end_x=R.END
var checkpoint=R.FLAG
var crates=R.CRATES.duplicate()
var pickups=R.PICKUPS.duplicate()
var grounds=R.GROUNDS.duplicate(true)
var green
var backdrop
var scenery
var shop_here=true

func setup(owner_node):
	god=owner_node
	profile=god.p
	mix=god.mix
	if profile.d.stage!=R.LAB:
		stage_no=int(profile.d.stage.right(1))
		shop_here=stage_no==2
		green=preload("res://levels/green.gd").new()
		add_child(green)
		green.setup(self)
	for g in grounds:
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
	backdrop=Node2D.new()
	add_child(backdrop)
	backdrop.z_index=-2
	backdrop.draw.connect(func():
		for x in [-90,205,552,1140,1513,1890,2440,2910,3420]:
			if x>=3000:continue
			backdrop.draw_texture(OAK,Vector2(x,0))
		for x in range(0,mini(end_x,3000),1760):backdrop.draw_texture(FENCE,Vector2(x,0)))
	storefront.z_index=-1
	storefront.position=Vector2(R.DOOR,260)
	storefront.scale=Vector2(SHOP_WIDTH/262.,.79)
	stall.position.y=-260
	storefront.add_child(stall)
	add_child(storefront)
	storefront.visible=shop_here
	# Godot retains the drawing commands until explicitly invalidated.
	scenery=preload("res://levels/scenery.gd").new()
	scenery.tiles=grounds
	scenery.stage_no=stage_no
	scenery.z_index=-1
	add_child(scenery)
	if green:green.panels(self,backdrop,scenery)
	instruction.z_index=-1
	add_child(instruction)
	if stage_no<=1:lesson_art()
	if green:
		var details=preload("res://levels/life.gd").new()
		details.room=self
		details.z_index=-1
		add_child(details)
	else:instruction.hide()
	hero=Hero.new()
	add_child(hero)
	hero.setup(self)
	if green:green.course.stream(hero.position.x)
	for i in (0 if green else R.DUMMIES.size()):
		var enemy=Target.new()
		targets.append(enemy)
		add_child(enemy)
		enemy.setup(self,i,R.DUMMIES[i])
	if profile.d.flag:flag_time=-1000
	for x in crates:
		if profile.d.ledger.has("box%d"%x):spawn_coins(x,true)
	snap_camera()

func create_body(body,box):
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=Vector2(box[2],box[3])
	body.position=Vector2(box[0],box[1])+shape.shape.size*.5
	body.add_child(shape)
	add_child(body)

var kick_until=-1
var kick_dir=0
var coin_at=-1000
var look=0.
func impact(dir,strong):
	kick_dir=dir
	kick_until=n+(80 if strong else 48)
	if profile.options.vibrate and OS.has_feature("mobile"):Input.vibrate_handheld(28 if strong else 16)
	spark(hero.position+Vector2(dir*34,-24),"fff6cf",115)
var focus_x=-1.
var lift_y=0.
var desired_y=0.
func snap_camera():
	if green:
		var boss=green.boss!=null
		var zoom=1.96 if boss else 2.2
		look=lerpf(look,clampf(hero.velocity.x/R.RUN,-1.,1.)*58.,.092)
		var target=clampf(hero.position.x-269+look,0,end_x-455)
		if green.left_edge>=0:target=green.left_edge-(33 if boss else 0)
		if focus_x<0 or abs(target-focus_x)>460:focus_x=target
		focus_x=lerpf(focus_x,target,.17)
		if hero.is_on_floor() or hero.splash_at>=0:desired_y=clampf(260-hero.position.y,0,185)
		if hero.position.y<110:desired_y=maxf(desired_y,120.-hero.position.y)
		if boss:desired_y=clampf(desired_y,46,90)
		lift_y=lerpf(lift_y,desired_y,.14)
		camera=roundi(focus_x)
		god.world_layer.scale=Vector2.ONE*zoom
		var kick=kick_dir*sin((kick_until-n)*.11)*3 if profile.options.shake and kick_until>n else 0.
		god.world_layer.offset=god.inset+Vector2(round(-focus_x*zoom+kick),round((-38 if boss else -96)+lift_y*1.46))
		return
	god.world_layer.scale=Vector2(2,2)
	god.world_layer.offset.y=0

	camera=clampi(roundi(hero.position.x-205),0,end_x-510)
	god.world_layer.offset.x=-camera*2

func on_screen(x):
	return x>=camera+14 and x<=camera+(568 if green else 626)

func danger(pos):
	if green and pos.x>=3000 and pos.y>=255:
		var z=green.course.zone(pos.x)
		if z:
			for pit in z.hazards:
				if pos.x>=z.position.x+pit[0] and pos.x<z.position.x+pit[1]:return pit[2]
	if pos.x>=(910 if green else 920) and pos.x<=(1010 if green else 990) and pos.y>=(258 if green else 229):return "electric"
	return ""

func nearest(direction):
	if not direction:return null
	var pick=null
	var closest=100.
	for e in targets:
		if not e.available or e.state in ["flight","held","down","roll","hop"]:continue
		var delta=e.position-hero.position
		if e.boss:
			if delta.x*direction>=0 and absf(delta.x)<49 and hero.position.y>119:return e
			continue
		if delta.x*direction<0 or delta.y>=44*e.size_factor or delta.y< -14:continue
		if abs(delta.x)<=13+e.size_factor*11 and abs(delta.x)<closest:
			pick=e
			closest=abs(delta.x)
	return pick

func spark(pos,color,life):
	if fx.size()>=32 or absf(pos.x-camera-310)>620:return
	fx.append([pos,color,n,life])

func gold_flash(pos):
	coin_at=n
	spark(pos-Vector2(0,35),GOLD,350)

func spawn_coins(x,old=false):
	for j in 5:
		var key="coin%d.%d"%[x,j]
		if key not in profile.d.ledger:
			coins.append([Vector2(x,211 if x==670 else 259),j,key,n-(500 if old else 0),crates[x]/5])

func coin_pos(c):
	var f=clampf((n-c[3])/350.,0.,1.)
	var arc=sin(f*PI/.7)*32 if f<.7 else sin((f-.7)*PI/.3)*9
	return c[0]+Vector2(round((c[1]-2)*16*f),-10-round(arc))

func smash(x):
	if profile.claim("box%d"%x,0,2):
		cracked[x]=n
		spawn_coins(x)
		mix.cue("vase" if green and x>1200 else "wood",1)
		spark(Vector2(x,190 if x==670 else 240),"ffad53",220)

func strike(dmg,seen,move):
	var count=0
	var loc=hero.position
	if green:green.course.break_at(loc,hero.dir,55 if move==6 else 44)
	for x in crates:
		var a=x-loc.x
		if abs(a)<48 and a*hero.dir>=-10 and abs((212 if x==670 else 260)-loc.y)<37 and not profile.d.ledger.has("box%d"%x):
			smash(x)
	for e in targets:
		if not e.available or seen.has(e.id):continue
		var diff=e.position-loc
		var reach=65 if e.boss else (58 if move in [6,13] else 45)
		if move==191:
			if diff.y<5 or diff.y>78 or abs(diff.x)>24:continue
		elif abs(diff.x)>reach or (diff.x*hero.dir< -6 and move!=13) or diff.y>42*e.size_factor or diff.y< -22:continue
		if e.hit(dmg,loc.x,move):
			seen[e.id]=1
			count+=1
	return count

func projectile(w,pos,direction):
	var start=pos+Vector2(([0,0,17,11,10,10][w])*direction,-2 if w==2 else 0)
	shots.append([w,start,direction,n,0])
	if w==4:spark(start-Vector2(direction*29,0),"ff9955",210)
	spark(pos+Vector2(8*direction,0),GOLD,90)

const REACH=[246,212,286,410,344,384]
const SPEED=[6,7,10,12,6,11]
var blasts=[]
func projectiles():
	for i in range(blasts.size()-1,-1,-1):
		if n-blasts[i][1]>380:blasts.remove_at(i)

	for i in range(shots.size()-1,-1,-1):
		var s=shots[i]
		var w=s[0]
		if green and n==s[3] and w<2:continue
		var step=mini(SPEED[w],REACH[w]-s[4])
		s[1].x+=s[2]*step
		s[4]+=step
		var q=s[1]
		var spent=green!=null and green.course.break_at(q,s[2],9)
		var dmg=profile.stat(1) if w==5 else R.POWER[w]
		for x in crates:
			if not profile.d.ledger.has("box%d"%x) and abs(x-q.x)<17 and abs((191 if x==670 else 239)-q.y)<23:
				smash(x)
				spent=true
		for e in targets:
			if spent:break
			if not e.available:continue
			if abs(e.position.x-q.x)<15*e.size_factor and q.y<e.position.y and q.y>e.position.y-50*e.size_factor:
				if w!=4:e.hit(dmg,q.x-s[2]*16,16+w)
				spent=true
				break
		var expired=s[4]>=REACH[w]
		if w==4 and (spent or expired):
			blasts.append([q,n])
			mix.cue("blast",1)
			spark(q,"ff8439",300)
			for e in targets:
				var point=Vector2(e.position.x,clampf(q.y,e.position.y-48*e.size_factor,e.position.y))
				if point.distance_to(q)<72:e.hit(dmg,q.x,20)
			for x in crates:
				if abs(q.x-x)<72 and abs(q.y-(190 if x==670 else 240))<58 and not profile.d.ledger.has("box%d"%x):smash(x)
		if spent and w!=4:mix.cue("impact",3,1.,-6)
		if expired or spent or not on_screen(q.x):shots.remove_at(i)

func pickup():
	var pos=hero.position
	for i in range(coins.size()-1,-1,-1):
		var c=coins[i]
		var d=coin_pos(c)-pos
		if n-c[3]>=350 and abs(d.x)<21 and d.y>=-54 and d.y<=3:
			if profile.claim(c[2],c[4]):
				coin_at=n
				coins.remove_at(i)
				spark(pos-Vector2(0,44),GOLD,150)
				mix.cue("coin",1)
	for a in pickups:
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
			mix.cue("ammo",2)
		profile.claim(key)
		spark(pos-Vector2(0,20),MINT,350)
	if abs(pos.x-checkpoint)<18 and not profile.d.flag:
		profile.d.flag=checkpoint
		profile.save()
		flag_time=n
		mix.cue("coin",1,1.2)
	if abs(pos.x-670)<19 and pos.y<219 and not profile.d.ledger.has("secret"):profile.claim("secret")

func tap_door(pos):
	if near and hero.alive() and knock<0 and Rect2(R.DOOR-39,170,78,95).has_point((pos*2-god.world_layer.offset)/god.world_layer.scale):
		knock=n
		phase=0
		hero.interrupt()
		god.keys.release_all()
		return true
	return false

func tick(dt,keys):
	var state=int(near)+2*int(knock>=0 and phase==3)
	if state!=shop_state:
		shop_state=state
		stall.queue_redraw()
	var stage=3 if hero.grip and hero.released else (2 if hero.grip else (1 if hero.contact>=0 else 0))
	if stage!=lesson_state:
		lesson_state=stage
		instruction.stage=stage
		instruction.queue_redraw()
	n+=dt
	if knock>=0:
		var m=n-knock
		if phase<2 and m>=[100,330][phase]:
			phase+=1
			mix.cue("knock",1)
		if m>=550 and phase==2:
			phase=3
			mix.cue("door",3)
		hero.rig.pose(hero.h,profile.d.skins[hero.h],172,m,n)
		if m>=800:
			knock=-1
			god.go("shop")
			mix.cue("bell")
		queue_redraw()
		return
	profile.d.run[0]+=dt
	if lift<0 and abs(hero.position.x-528)<30 and hero.is_on_floor():lift=n
	if lift>=0 and n-lift>=500 and camera<710:
		var t=(n-lift-500)%3400
		if t<dt or abs(t-1700)<dt/2:mix.cue("jet",3)
		var f=clampf((t%1700)/1300.,0,1)
		panel.position.y=264.5-47*(f if t<1700 else 1-f)
	hero.tick(n,dt,keys)
	near=shop_here and (door_zone.overlaps_body(hero) or (abs(hero.position.x-R.DOOR)<48 and hero.is_on_floor()))
	if hero.death>=0:
		if n-hero.death>=850:god.go("lost")
	else:
		snap_camera()
		if hero.alive():pickup()
		projectiles()
		for e in targets:
			if e.available or e.state!="fade" or e.visible:e.tick(n)
		if green:green.advance()
		if hero.position.y>=280 and danger(hero.position)!="" and not electric:
			electric=true
			mix.cue("alert",0)
		if hero.is_on_floor():electric=false
		if not green and hero.position.x>=end_x and cleared():
			profile.finish()
			god.go("won")
	for i in range(fx.size()-1,-1,-1):
		if n-fx[i][2]>=fx[i][3]:fx.remove_at(i)
	# Static terrain, signs and pickups retain their commands between animation steps.
	if shots.size() or fx.size() or blasts.size() or n/33!=(n-dt)/33 or hero.revive>=0:
		last_render=camera
		queue_redraw()

func cleared():
	if green:return green.finished()
	return targets.all(func(e):return not e.available)

func _draw():
	if not hero:return
	for j in range(0 if green else 7):
		rect(922+j*10,286+(j+n/80)%4,8,2,"56bbf7")
		if n%1300>700:stroke(924+j*10,287,929+j*10,277+(j+n/70)%7,MINT,2)
	if not green:
		plate(943,250,24,21,DARK,RED)
		mid("!",943,250,24,15,GOLD)

	if near:draw_shop()
	var view=320+camera
	var radius=410+god.inset.x*.5
	if absf(527-view)<radius:
		timber(500,panel.position.y-4,55)
		for j in range(4):rect(507+j*13,panel.position.y+5,4,5,GOLD)
	if absf(checkpoint-view)<radius:
		flag(checkpoint,260,n-flag_time if profile.d.flag==checkpoint else -1,n)
		if profile.d.flag==checkpoint and n-flag_time<800:mid("Kaydedildi",checkpoint-34,161,84,11,MINT)
	for x in crates:
		if abs(x-view)>radius:continue
		if "box%d"%x in profile.d.ledger:continue
		var y=173 if x==670 else 221
		if green and x>1200:
			for j in 18:
				var w=roundi(10+sin(j*.19)*7)
				rect(x-w,y+4+j*2,w*2,2,"a43821")
				rect(x-w+2,y+4+j*2,w,2,"ee7a34")
			rect(x-13,y,26,5,GOLD)
			rect(x-16,y+19,32,4,GOLD)
			continue
		plate(x-20,y,40,39,"b35d38","4b2534",3)
		for i in 4:rect(x-16+i*9,y+4,6,31,"89412f")
		for j in [-1,1]:stroke(x-15*j,y+4,x+15*j,y+34,"f79c49",5)
		for i in [0,32]:
			rect(x-19,y+2+i,38,4,"ffb856")
			for q in [-16,14]:rect(x+q,y+3+i,2,2,"6f3f3a")
	for c in coins:
		if abs(c[0].x-view)>radius:continue
		var z=coin_pos(c)
		coin(z.x-6,z.y-7,n)
	for a in pickups:
		if abs(a[0]-view)>radius:continue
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
		var w=s[0]
		var t=n-s[3]
		draw_set_transform(s[1],0,Vector2(s[2],1))
		match w:
			0:
				for j in 4:
					draw_set_transform(s[1],t*.024+j*PI/2)
					draw_colored_polygon(PackedVector2Array([Vector2(-3,0),Vector2(0,-10),Vector2(3,-2)]),Color("f1fcff"))
					rect(0,-6,2,5,"637aa5")
				disc(0,0,3,DEEP)
			1:
				rect(-12,-2,11,4,"5a281b")
				rect(-5,-5,2,10,GOLD)
				draw_colored_polygon(PackedVector2Array([Vector2(-3,-3),Vector2(13,0),Vector2(-3,3)]),Color("f6ffff"))
				rect(-3,1,8,2,"7296bd")
			4:
				for j in 5:
					disc(-17-j*7,sin(t*.05+j)*2,3+j,Color(1,.87,.67,.36-.06*j))
				rect(-28-t%7,-3,24,6,"ff6215")
				rect(-22,-2,15,4,"fffdb1")
				plate(-13,-5,24,10,"496042",DEEP,2)
				rect(-8,-3,14,2,"bad068")
				for side in [-1,1]:
					rect(-13,side*6-2,7,4,"c33728")
				for j in 5:rect(7+j*2,j-5,3,10-2*j,"ff5131")
				rect(4,-5,3,10,"ffdb72")
			_:
				rect(-21,-1,18,2,"87eeff88" if w==5 else "ffa33498")
				plate(-6,-3,12,6,MINT if w==5 else GOLD,"37233a",2)
				rect(-4,-1,8,2,TEXT)
		draw_set_transform(Vector2.ZERO)
	for blast in blasts:
		var f=(n-blast[1])/380.
		var pt=blast[0]
		draw_arc(pt,8+64*f,0,TAU,32,Color(1,.88,.5,1-f),3)
		for j in 9:
			var q=pt+Vector2.from_angle(j*TAU/9)*(12+45*f)
			disc(q.x,q.y,24*(1-f),"a63828" if f<.65 else "584655")
			disc(q.x,q.y,19*(1-f),"ff8625")
			disc(q.x,q.y,13*(1-f),"fff6a0")
	for a in fx:
		var f=(n-a[2])/float(a[3])
		for j in (10 if profile.options.effects_full else 5):
			var q=a[0]+Vector2.from_angle(j*TAU/10)*f*(24+j%3*9)
			rect(q.x,q.y,4-2*f,4-2*f,a[1])
	for e in targets:
		if green and not e.boss and green.left_edge>=0 and e.available and n-e.start<250 and e.state=="idle":
			mid("!",e.position.x-10,e.position.y-66*e.size_factor,20,16,GOLD)
		if e.state=="wind" and not e.damage_done and not e.boss:
			var wx=clampf(e.position.x,camera+16,camera+(566 if green else 624))
			var wy=e.ground-68*e.size_factor
			plate(wx-14,wy-17,28,20,DARK,RED)
			mid("!",wx-10,wy-18,20,15,GOLD)
			rect(wx-14,wy+3,28*e.state_age/R.TARGETS[e.type].wind,2,RED)
	var pos=hero.position
	if hero.revive>=0:
		for j in 18:
			var u=fmod((n-hero.revive)*.001+j*.08,1.)
			sparkle(pos.x+sin(u*9+j)*21,pos.y-u*76,MINT,2)
	if green and green.arrow_until>n:
		icon(13,camera+538,165+sin(n*.008)*6,GOLD)
	if hero.charge>=0 and hero.h==2:
		var f=clampf((n-hero.charge)/(1200. if hero.h==0 else 550.),0,1)
		rect(pos.x-20,pos.y-62,40,4,DARK)
		rect(pos.x-20,pos.y-62,f*40,4,MINT if f>=1 else GOLD)
	if cleared():
		icon(13,end_x,211+sin(n*.006)*4,MINT)
		mid("ÇIKIŞ",end_x-25,178,50,12,MINT)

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

func lesson_art():
	if green and green.lesson(self):return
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

func draw_shop():
	var x=R.DOOR

	if near and knock<0:
		plate(x-59,97,118,24,DARK,MINT)
		mid("Kapıya dokun",x-59,101,118,11,MINT)
