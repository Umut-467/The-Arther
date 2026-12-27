extends "res://ui/paint.gd"
const ROWS="res://data/green.json"
const Rig=preload("res://actors/rig.gd")
var rows=JSON.parse_string(FileAccess.get_file_as_string(ROWS))
var g
var id=0
var last=0
var elapsed=0
var frame=0
var active_row=-1
var lines=[]
var line=""
var who=""
var shown=0
var wait=0
var idle=0
var figures=[]
var oak=preload("res://actors/oak.gd").new()
var talking=false
var duration=700
const SETS=preload("res://art/sets.png")

func _ready():
	hide()
	add_child(oak)
	oak.scale.x=-1
	for i in 5:
		var a=Rig.new()
		add_child(a)
		figures.append(a)

func start(game,first,end):
	g=game
	show()
	last=end
	begin(first)

func begin(number):
	id=number
	elapsed=0
	active_row=-1
	idle=0
	line=""
	lines.clear()
	tick(0)

func next_line():
	g.mix.voice.stop()
	if lines.is_empty():
		line=""
		return
	var pair=lines.pop_front().split(" — ",true,1)
	who=pair[0]
	line=pair[-1]
	duration=200 if line.length()<9 else (400 if line.length()<25 else (700 if line.length()<54 else 1000))
	wait=0
	shown=0

func tap(skip):
	if idle>=3000:
		idle=0
		return
	idle=0
	if skip:complete()
	elif line!="":
		if shown<line.length():
			shown=line.length()
			g.mix.voice.stop()
		else:next_line()

func complete():
	g.mix.voice.stop()
	for j in range(1,id+1):g.p.d.ledger["scene%d"%j]=true
	g.p.save()
	if id<last:
		begin(id+1)
		return
	hide()
	if id==7:
		g.p.finish()
		g.go("won")
	else:
		g.go("play")
		if id==6:g.room.green.boss.begin()

func tick(dt):
	idle+=dt
	if line=="":
		elapsed+=dt
		frame=1+int(elapsed*12/1000)
		var i=active_row
		if i<0 or frame>rows[i][3]:
			i=-1
			for k in rows.size():
				if rows[k][0]==id and rows[k][2]<=frame and frame<=rows[k][3]:
					i=k
					break
			if i<0:
				complete()
				return
			active_row=i
			if rows[i][4]!="":
				lines.assign(rows[i][4].split(" / "))
				next_line()
			if id==1 and frame==1:g.mix.cue("clack")
			if id==5 and frame==55:g.mix.cue("stomp")
			if id==6 and frame==19:g.mix.cue("rise")
	else:
		wait+=dt
		if shown<line.length():
			shown=mini(line.length(),int(wait*line.length()/duration))
			if who!="Ekran" and shown<line.length() and wait==dt:g.mix.talk(who,duration)
			if shown==line.length():g.mix.voice.stop()
	update_cast()
	queue_redraw()

func person(index,k,x,y,s,dir=1,action=0):
	var a=figures[index]
	a.show()
	a.mood=3 if id==2 and frame in range(91,102) else 0
	a.scale=Vector2(s*dir,s)
	a.position=Vector2(x,y)
	a.village="A" if k==4 else ""
	a.mouth=1+(g.now/94)%2 if line!="" and who!="Ekran" and shown<line.length() and ((index==0 and who=="Jack") or (index==1 and who in ["Muhafız","Değirmenci"])) else 0
	a.acting="pocket" if id==4 and index==0 and frame>=25 and frame<49 else ("rest" if k!=4 else "")
	a.pose(k,0,action,elapsed,g.now,dir)

func update_cast():
	for a in figures:
		a.hide()
		a.rotation=0
		a.walk=-1
	oak.hide()
	match id:
		2:
			if frame>=91:
				var t=smoothstep(97,111,frame)
				person(0,0,151+83*t,222+20*t,2.12)
				figures[0].rotation=(t-1)*1.53
			elif frame>24:
				for j in 3:
					person(j,6,390+j*55-frame,235,1.16)
					figures[j].walk=elapsed
		3:
			person(0,0,234+minf(325,frame*5),243,2.2)
			figures[0].walk=elapsed
		4:person(0,0,245,244,2.12)
		5:
			person(0,0,164+smoothstep(99,122,frame)*141,234,1.65)
			if frame in range(99,122):figures[0].walk=elapsed
			for j in 3:
				if frame>96:
					person(j+1,4,526+j*55-mini(145,(frame-96)*7),234-j%2*8,1.35,-1,83 if j==0 else 0)
					figures[j+1].variant=j
					if frame<117:figures[j+1].walk=elapsed+j*140
				else:person(j+1,6,460+j*42,234,.85)
		6,7:
			oak.show()
			oak.position=Vector2(468,235)
			oak.pose(0,elapsed,"dormant" if frame<19 or id==7 else "awake",id==7)
			if id==6:person(0,0,146+minf(frame,41)*3-maxf(0,frame-42)*4,235,1.65)
			else:
				person(1,6,370,234,1.45,-1)
				if frame<68:person(0,0,235,234+maxi(0,frame-55)*5,1.46,1,48)

func _draw():
	if not visible:return
	var f=frame
	if id==1:
		rect(0,0,640,360,"0d1028")
		for i in 70:disc((i*179+elapsed/80)%640,16+(i*71)%280,1,"accef9")
		if f<37 or f>=133:
			disc(83,237,132,"508bdc")
			disc(55,245,124,"253977")
			for j in [-1,1]:
				plate(368+104*j,90,90,72,"2c5c90","c3e4fa")
				for k in 4:rect(378+104*j+k*20,95,2,60,MINT)
			plate(346,62,137,132,"c8d6e0","454d72")
			plate(357,98,115,46,DEEP,"62829b")
			mid("ARTHER",357,109,115,16,MINT if f<133 else RED)
			stroke(415,65,420+sin(f*.2)*24,30,TEXT,3)
		else:
			lab(f)
	elif id==3 or (id==2 and f>=91):
		setting(1)
	elif id==4:
		market(f)
	elif id in [2,5]:
		setting(3)
		var angle=f*.075 if id==2 else (3.75-3.75*pow(1.-minf(1.,f/100.),2))
		for j in 4:
			draw_set_transform(Vector2(130,139),angle+j*PI/2)
			stroke(0,0,0,-62,"57322a",5)
			rect(1,-61,14,43,"ffda96")
			for k in 6:rect(0,-61+k*7,16,1,"994531")
		draw_set_transform(Vector2.ZERO)
		disc(130,139,6,"4d2130")
		for j in 18:
			var y=62+sin(j*.19)*25
			var x=29+j*34
			draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+22,y+4),Vector2(x+12+5*sin(f*.2+j),y+23)]),Color([GOLD,RED,MINT][j%3]))
		if id==5:
			cut(5,44+smoothstep(42,76,f)*40,136+sin(f*.4)*float(f>42 and f<76)*2,64,99)
			if f>40:
				draw_rect(Rect2(0,0,640,360),Color(.08,.03,.19,.55*smoothstep(40,83,f)))
				for j in 3:draw_arc(Vector2(331,-60),posmod((f-40)*6+j*145,435),0,PI,55,Color("fe335579"),4)
	else:
		sky(g.now,elapsed/16)
		deck(0,235,640)
		if id==7:
			rect(200,232,80,67,DEEP)
			if f<37:plate(200,224,80,14,"696175",DEEP)
			else:
				for j in 7:disc(206+j*9,225-(j*12+g.now/18)%45,9,"9fd85f99")
	rect(0,0,640,22,DEEP)
	rect(0,327,640,33,DEEP)
	
	if line!="" and who=="Ekran":
		plate(97,258,446,55,"0c1f34",RED if id==1 else GOLD)
		mid(line.left(shown),102,270,436,16,MINT if id==1 else TEXT)
		if shown==line.length():mid("Devam  ›",430,292,103,11,GOLD)
	elif line!="":
		plate(39,245,562,81,DARK,"ffd16b")
		if who!="Ekran":label(who,57,251,13,GOLD)
		var words=line.left(shown)
		var split=words.rfind(" ",60) if words.length()>60 else -1
		label(words if split<0 else words.left(split),57,272,14,TEXT,0,522)
		if split>=0:label(words.substr(split+1),57,291,14,TEXT,0,522)
		if shown==line.length():label("Devam  ›",512,305,11,MINT)
	if idle<3000:
		plate(551,28,75,32,DARK,GOLD)
		mid("Atla",551,34,75,14)

func setting(i):
	draw_texture_rect_region(SETS,Rect2(0,0,640,360),Rect2(i%2*836+2,int(i/2)*470+2,832,466))

func lab(f):
	var t=smoothstep(42,62,f)-smoothstep(79,96,f)
	var push=smoothstep(96,109,f)-smoothstep(115,126,f)
	var zoom=1.+.55*t+.32*push
	var focus=Vector2(320+t*43+push*69,170)
	draw_set_transform(Vector2(320,170)-focus*zoom,0,Vector2.ONE*zoom)
	setting(0)
	for side in [51,582]:
		for j in 6:draw_arc(Vector2(side+sin(f*.25+j)*14,201-posmod(j*27+f*2,135)),2+j%3,0,TAU,9,Color("caffffaa"),1)
	cut(0,82,115+sin(f*.2)*2,254,245)
	var hand=Vector2(354+89*push,264-78*t-69*push)
	var elbow=Vector2(303,279-18*t)
	for layer in [[45,"111424"],[38,"484059"],[22,"787286"],[6,"52e5f3"]]:
		draw_line(elbow,hand,Color(layer[1]),layer[0])
	for j in range(1,6):
		var joint=elbow.lerp(hand,j/6.)
		draw_set_transform(Vector2(320,170)+(joint-focus)*zoom,(hand-elbow).angle(),Vector2.ONE*zoom)
		rect(-3,-22,6,44,"191831")
		rect(-1,-20,3,40,"a496a8")
		rect(-2,-6,5,12,"409abc")
		rect(-1,-5,3,10,"79ffff")
	draw_set_transform(Vector2(320,170)-focus*zoom,0,Vector2.ONE*zoom)
	if f<96:cut(1,hand.x-26,hand.y-80,86,84)
	for j in 4:
		var p=hand+Vector2(-13+j*8,0)
		var d=Vector2(6,-14+j*2).rotated(push*1.8)
		draw_line(p,p+d,Color("151222"),10)
		draw_line(p,p+d,Color("a698aa"),6)
		draw_line(p,p+d*.4,Color("4e455b"),6)
	if push>.88:disc(445,194,15,"ff40458a")
	draw_set_transform(Vector2.ZERO)

func market(f):
	setting(2)
	var nod=sin(g.now*.012)*2
	cut(2,383,117+nod,149,138)
	if who=="Satıcı" and shown<line.length() and line!="":
		disc(437,170+nod,3+(g.now/80)%2,"622433")
		rect(435,171+nod,5,2,"ec8460")
	for i in 14:
		rect(328+i*20,229,20,72,"55291f")
		rect(329+i*20,232,18,66,["af5a26","c67734"][i%2])
		rect(331+i*20,234,2,63,"eea65c")
		disc(337+i*20,247,1.8,DEEP)
	plate(320,226,284,13,"e79a4b","60262a")
	for i in 12:
		var x=500+i%7*14
		var y=220-int(i/7)*11
		disc(x,y,8,"542125")
		disc(x,y,7,[RED,GOLD,"afcb38"][i%3])
		rect(x-4,y-4,3,2,TEXT)
		stroke(x,y-6,x+4,y-10,"558830",3)
	var u=386+sin(g.now*.008)*20
	var v=222-35*(smoothstep(19,25,f)-smoothstep(37,43,f))
	if v>217:plate(u-17,222,38,7,"c6f8ff","314055")
	for layer in [[18,"471522"],[14,"e5955a"],[8,"ffca89"]]:
		stroke(410,203,u,v,layer[1],layer[0])
		stroke(u,v,u-14,v-2,layer[1],layer[0])
