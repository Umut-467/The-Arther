extends "res://levels/scenery.gd"
const NAMES=[
	["Elma Bahçesi","Çatı Pazarı","Kuşçu Avlusu","Sarmaşıklar","Gül Geçidi","Çan Meydanı","Fener Yolu","Şafak Çarşısı"],
	["Dere Boyu","Un İskelesi","Su Kemerleri","Sazlık","Eski Çark","Yel Sırtı","Çağlayan","Kavak Köprüsü","Kıyı Bahçesi"],
	["Batı Burcu","Sancak Yolu","Kuzey Kapısı","Taş Köprü","Nöbet Yeri","Hisar","Çifte Kule","Doğu Surları","Kemerli Yol","Son Avlu"]]
const PATHS=[[0,35,72,110,145,100,50,0],[0,44,88,55,30,74,42,0],[0,26,0,34,74,116,64,0],
	[0,0,45,88,127,88,39,0],[0,52,90,44,0,35,71,0],[0,37,72,25,0,0,41,0],
	[0,50,96,51,84,128,63,0],[0,33,77,36,0,50,0,0],[0,40,80,120,80,43,9,0],
	[0,0,34,0,38,79,40,0],[0,28,72,36,73,116,67,0],[0,43,0,0,32,63,28,0]]
const FORT=preload("res://art/land3.png")
const FLAGS=preload("res://art/land1.png")
const WHEEL=preload("res://levels/rotor.gd")
var world
var idx
var led
var mark
var arena
var gate
var path=[]
var world_steps=[]
var moving=[]
var ladders=[]
var prizes=[]
var crates=[]
var fans=[]
var clock=-1
var overlay=preload("res://levels/market.gd").new()
var ground_path=false
var cavern=false
var flag_x=-1
var blocks=[]
var hazards=[]
var fragments=[]
var title=""
func floor_at(x,y):
	for a in path:
		if x>=a[0] and x<=a[0]+a[2] and abs(a[1]-y)<4 and not a[3].get_child(0).disabled:return true
	return false
func pad(x,y,width,kind=0):
	var body=AnimatableBody2D.new() if kind in [1,2] else StaticBody2D.new()
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=Vector2(width,10)
	shape.one_way_collision=true
	body.position=Vector2(x+width*.5,y+5)
	body.add_child(shape)
	add_child(body)
	path.append([x,y,width,body,kind])
	world_steps.append([x+position.x,y,width,10])
	if kind:moving.append([body,body.position,kind,-1,width])
func prize(x,y,amount):
	var key=mark+"p"+str(prizes.size())
	prizes.append([Vector2(x,y),amount,key,led.has(key)])
func pot(x,y,type):
	var key=mark+"b"+str(crates.size())
	crates.append([Vector2(x,y),type,key,led.has(key)])
func make(w,i,battle,finish):
	world=w
	idx=i
	led=w.room.profile.d.ledger
	mark="road.%d."%i
	arena=battle
	gate=finish
	stage_no=w.level
	cavern=not gate and not arena and (i+stage_no)%7 in [2,3]
	ground_path=cavern or arena or gate or i%4==0 or (stage_no==1 and i%3==0)
	title="Muhafız Kapısı" if gate else NAMES[stage_no-1][i/6]
	if i%3==0 or arena or gate:flag_x=64 if not gate else 350
	add_child(overlay)
	overlay.z=self
	if ground_path:pad(0,260,1520)
	if gate:
		pot(270,260,6)
		if stage_no==3:
			for q in [[623,204,98],[676,151,124],[761,99,134],[884,69,116],[942,99,124],[1027,151,124],[1106,204,98]]:
				pad(q[0],q[1],q[2])
		return
	if arena:
		for q in [[742,207,103],[865,157,175],[1086,199,92],[1239,147,141],[1000,101,88]]:
			pad(q[0],q[1],q[2])
		ladder_at(788,207,260)
		prize(1046,85,27)
		pot(1300,147,6)
		pot(970,157,i%5)
		pot(590,260,4)
	else:
		var rng=RandomNumberGenerator.new()
		rng.seed=48191+773*i+231*stage_no
		var layout=PATHS[(i*5+stage_no+i/12*3)%PATHS.size()]
		for k in 8:
			var x=k*190
			var y=260-layout[k]
			var width=190 if k==7 else rng.randi_range(112,144)
			var kind=0
			if k>0 and k<7 and not ground_path:
				if stage_no==2 and (i+k)%3==0:kind=1
				elif i%5==1 and k==4:kind=2
			if not ground_path or y<260:pad(x,y,width,kind)
			if k==0 or k==7:continue
			if not kind and k in [2,5]:
				pot(x+60,y,(i*3+k+stage_no)%7)
			if k==3 and i%2==0:
				for n in 3:prize(x+24+33*n,y-19-9*sin(PI*n*.5),4)
			if k==1 and y<260 and ground_path:ladder_at(x+47,y,260)
			if not ground_path and k in [1,5]:
				var gap=190-width
				for n in 3:
					var f=(n+1.)/4.
					prize(x+width+gap*f,lerpf(y,260-layout[k+1],f)-16-sin(f*PI)*39,5 if cavern else 3)
		# Optional third tier. The central arch always rejoins the main path.
		var high=260-layout[2]-48
		pad(406,high,96)
		pad(536,high-31,114,3 if i%3==1 else 0)
		pad(705,high-40,121)
		prize(594,high-47,12)
		pot(783,high-40,6)
		if ground_path:
			# Break the brick wall to open a covered bottom passage.
			if layout[3]>=60 or layout[4]>=60:
				var u=593 if layout[3]>=60 else 781
				pot(u,260,7)
				var wall=StaticBody2D.new()
				w.room.create_body(wall,[u-10,210,20,50])
				wall.reparent(self,false)
				if led.has(crates[-1][2]):wall.get_child(0).disabled=true
				blocks.append([crates[-1][2],wall])
				prize(u+70,243,30)
			pot(1184,260,2)
		elif i%5==2 or (stage_no==3 and i%3==1):hazards.append([905,950,"spike" if i%2==0 else "lava"])
	if stage_no==2 and not cavern:
		for x in [320,1160]:
			var rotor=WHEEL.new()
			rotor.position=Vector2(x,111)
			add_child(rotor)
			fans.append(rotor)
func ladder_at(x,y,bottom):
	ladders.append(Vector3(x,y,bottom))

func strike(at,dir,reach):
	var r=world.room
	for c in crates:
		if c[3] or absf(at.x-c[0].x)>reach+12 or (c[0].x-at.x)*dir< -12 or absf(at.y-c[0].y)>39:continue
		var kind=c[1]
		if not r.profile.claim(c[2],12 if kind==6 else 3,2):continue
		c[3]=true
		for block in blocks:
			if block[0]==c[2]:block[1].get_child(0).set_deferred("disabled",true)
		if kind in [2,4,6] and (idx+kind)%3==0:
			r.hero.hp=minf(r.profile.stat(0),r.hero.hp+(28 if kind==6 else 8))
			r.mix.cue("ready",2)
		elif kind==6 and idx%5==1:
			var w=1 if stage_no>1 and idx%2 else 0
			if r.profile.stocked(w):
				r.profile.d.ammo[w]+=3
				r.profile.select_weapon()
				r.mix.cue("ammo",1)
		if kind==7:r.mix.cue("bell",1)
		r.mix.cue("pot" if kind in [2,3,4] else ("loot" if kind==6 else "splinter"),2)
		fragments.append([c[0],r.n,kind])
		r.gold_flash(position+c[0])
		overlay.queue_redraw()
		return true
	return false

func tick(h):
	var r=world.room
	var t=r.n
	var local=h.position-position
	for blade in fans:
		blade.visible=absf(blade.position.x+position.x-r.camera-300)<490
		if blade.visible:blade.rotation=t*.00055
	for a in moving:
		var drift=sin(t*.0024+idx)*15
		if a[2]!=3:a[0].position=a[1]+(Vector2(drift,0) if a[2]==1 else Vector2(0,drift))
		elif a[3]<0:
			if absf(local.x-a[1].x)<a[4]*.5+5 and absf(local.y-a[1].y+5)<3 and h.is_on_floor():a[3]=t
		elif t-a[3]>2350:
			a[0].get_child(0).set_deferred("disabled",false)
			a[3]=-1
		elif t-a[3]>=430 and not a[0].get_child(0).disabled:
			a[0].get_child(0).set_deferred("disabled",true)
			r.mix.cue("splinter",3)
	for j in range(fragments.size()-1,-1,-1):
		if t-fragments[j][1]>=375:fragments.remove_at(j)
	if clock!=t/50:
		clock=t/50
		overlay.queue_redraw()
	if local.x<0 or local.x>1520:return
	if flag_x>=0 and local.x>=flag_x and local.x<flag_x+100 and r.profile.d.flag<position.x+flag_x and (world.next>=world.waves.size() or world.MARKS[world.next]>position.x+flag_x):
		r.profile.d.flag=int(position.x)+flag_x
		r.profile.queue_save()
		r.flag_time=t
		r.mix.cue("bell",3,1.1)
	for c in prizes:
		if c[3] or absf(local.x-c[0].x)>20 or absf(local.y-19-c[0].y)>24:continue
		if r.profile.claim(c[2],c[1]):
			c[3]=true
			r.mix.cue("coin",2)
			r.gold_flash(h.position)
			overlay.queue_redraw()

func _draw():
	if cavern:
		for i in 9:
			var x=i*182
			rect(x,-50,184,360,"2e2739")
			for k in 6:
				var u=x+32*k
				var v=24+posmod(i*23+k*43+idx,60)
				rect(u,0,30,v,"514456")
				rect(u,v,25,6,"483945")
				rect(u+4,8,21,v-12,"79656a")
			for k in 5:
				rect(x+k*37,95+k*9,26,212,"392f42")
				rect(x+k*37+3,95+k*9,4,202,"433546")
			if i%2==1:
				disc(x+21,142,33,"ffad3226")
				rect(x+18,144,6,20,"975336")
				disc(x+21,140,8,"f67b21")
				disc(x+19,137,5,GOLD)
	elif stage_no==3:
		for x in [0,410,836,1258]:draw_texture_rect(FORT,Rect2(x,-19,440,288),false)
	else:
		for x in [92,819]:
			draw_texture(OAK,Vector2(x-96,0))
			draw_texture_rect(FLAGS,Rect2(x+81,3,440,259),false)
	for rotor in fans:
		var x=rotor.position.x
		plate(x-41,111,82,152,"ffd597","492233")
		for j in 4:rect(x-31+j*19,117,6,143,"9c5536")
		for j in 12:rect(x-5-j*4,66+j*4,10+j*8,5,"a13930" if j%2 else "d95638")
		plate(x-16,173,32,46,"472830","a34327")
	if not ground_path:
		for j in 12:rect(0,270+12*j,1520,12,Color("479ec1").lerp(Color("20335f"),j/11.))
		for j in 6:
			var panel=path[j+1]
			if panel[4]:continue
			for k in [-1,1]:
				var u=panel[0]+panel[2]*.5+panel[2]*.3*k
				rect(u-4,panel[1],9,288-panel[1],"462437")
				rect(u-2,panel[1],4,284-panel[1],"9d5734")
				stroke(u,panel[1]+25,u-k*24,panel[1],"3b2532",4)
				rect(u-10,288,20,2,"a0deec")
			if stage_no==1 and panel[1]<190 and j%2==1:cut(3,panel[0],panel[1]-48,panel[2],326-panel[1])
		for pit in hazards:
			for i in range(pit[0],pit[1],9):
				if pit[2]=="lava":rect(i,261,10,42,"ee5222")
				else:
					for k in 6:rect(i+4-k,257+k*3,1+2*k,4,"d9e5ea" if k<4 else "6a6a7d")
	for rope in ladders:
		for dx in [-11,11]:
			rect(rope.x+dx-2,rope.y,5,rope.z-rope.y,"522532")
			rect(rope.x+dx-1,rope.y,2,rope.z-rope.y,"cd813a")
		for y in range(int(rope.y)+5,int(rope.z),9):rect(rope.x-13,y,26,4,"f1b766")
	for a in path:
		if a[4]:continue
		var x=a[0]
		var y=a[1]
		var width=a[2]
		if y==260:
			deck(x,y,width)
			rect(x,364,width,50,"462a3a")
		elif cavern or stage_no==3:
			for row in 2:
				for l in range(0,width,26):
					var size=mini(width-l,26)
					rect(x+l,y+8*row,size,8,"302537")
					if size>2:
						rect(x+l+1,y+8*row+1,size-2,6,"82646a" if row else "b89983")
						rect(x+l+1,y+8*row+1,size-2,2,"e6c4a5")
		else:timber(x,y,width)
	if flag_x>=0 and not gate:
		post(141,187,260,2)
		board(141,180,130,28,-.025)
		mid(title,79,172,124,11,"482133")
