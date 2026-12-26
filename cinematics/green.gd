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
			shown=mini(line.length(),int(wait*line.length()/3000))
			if who!="Ekran" and shown<line.length() and wait%190<dt:g.mix.syllable(0 if who=="Jack" else 1,142)
			if shown==line.length():g.mix.voice.stop()
	update_cast()
	queue_redraw()

func person(index,k,x,y,s,dir=1,action=0):
	var a=figures[index]
	a.show()
	a.scale=Vector2(s*dir,s)
	a.position=Vector2(x,y)
	a.village="A" if k==4 else ""
	a.mouth=1+(g.now/94)%2 if line!="" and who!="Ekran" and shown<line.length() and ((k==0)==(who=="Jack")) and index<2 else 0
	a.pose(k,0,action,elapsed,g.now,dir)

func update_cast():
	for a in figures:a.hide()
	oak.hide()
	match id:
		2:
			if frame>=91:person(0,0,275,235,2.7,1,183 if frame<105 else 0)
			elif frame>24:
				for j in 3:person(j,6,390+j*55-frame,234,1.16)
		3:person(0,0,158+minf(43,frame*2),234,2.2,1,48 if frame>=43 else 0)
		4:
			person(0,0,191,234,1.9)
			person(1,6,410,221,1.8,-1)
		5:
			person(0,0,164+maxi(0,frame-120)*2,234,1.65)
			for j in 3:
				if frame>96:person(j+1,4,535+j*55-mini(145,(frame-96)*7),234,1.35,-1,83 if j==0 else 0)
				else:person(j+1,6,69+j*36,234,.85)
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
			for i in 6:
				plate(22+105*i,34,86,192,"205450","5c7881")
				for j in 8:disc(37+105*i+j*7,52+(f+j*31)%139,3,MINT)
			plate(116,44,380,125,DEEP,RED if f>=79 else MINT)
			for j in 51:
				var h=17+sin(f*.24+j*.5)*12
				rect(130+7*j,96-h,4,h,RED if f>=79 else MINT)
			disc(304,131,36,"373049")
			plate(237,158,132,92,"262438","191527")
			plate(385,138,57,62,"503440",TEXT)
			disc(414,166,17,"d89d73")
			if f>=97:disc(420,192,11,RED if f>102 else GOLD)
	elif id==3 or (id==2 and f>=91):
		rect(0,0,640,360,"76453d")
		for j in 18:rect(j*36,0,33,244,"bb7754")
		plate(317,47,175,136,"e9c286","62372e")
		for j in 3:
			disc(360+43*j,106+22*(j%2),21,"543435")
			disc(360+43*j,110+22*(j%2),15,"ffca82")
			for eye in [-5,5]:rect(359+j*43+eye,105+22*(j%2),3,8,DEEP)
		plate(73,193,263,44,"915542",DEEP)
		deck(0,235,640)
	else:
		sky(g.now,elapsed/16)
		deck(0,235,640)
		if id in [2,5]:
			plate(375,96,91,139,"ffdb97","71332c")
			for j in 4:
				draw_set_transform(Vector2(420,112),j*PI/2+minf(3.,f*.09) if id==5 else j*PI/2+f*.08)
				rect(-5,-86,10,87,"6b3620")
				rect(0,-85,21,59,"ffdda4")
				for k in 6:rect(0,k*10-85,22,2,"b77336")
			draw_set_transform(Vector2.ZERO)
			if id==5 and f>54:rect(0,0,640,235,"860f3592")
			if id==5 and f<=18:
				for i in 6:stroke(i*65+f*17,65+i*8,i*65+8+f*17,60+i*8,DEEP,3)
		if id==4:
			plate(338,70,214,32,RED,DEEP)
			for i in 5:rect(344+42*i,73,19,26,TEXT)
			plate(314,194,255,41,"ba6d37","753d28")
		if id==7:
			rect(200,232,80,67,DEEP)
			if f<37:plate(200,224,80,14,"696175",DEEP)
			else:
				for j in 7:disc(206+j*9,225-(j*12+g.now/18)%45,9,"9fd85f99")
	rect(0,0,640,22,DEEP)
	rect(0,327,640,33,DEEP)
	mid(rows[active_row][1],108,2,425,13,TEXT)
	if line!="":
		plate(39,245,562,81,DARK,"ffd16b")
		label(who,57,251,13,GOLD)
		var words=line.left(shown)
		var split=words.rfind(" ",60) if words.length()>60 else -1
		label(words if split<0 else words.left(split),57,272,14,TEXT,0,522)
		if split>=0:label(words.substr(split+1),57,291,14,TEXT,0,522)
		if shown==line.length():label("Devam  ›",512,305,11,MINT)
	if idle<3000:
		plate(551,28,75,32,DARK,GOLD)
		mid("Atla",551,34,75,14)
