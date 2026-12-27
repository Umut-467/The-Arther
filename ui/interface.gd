extends "res://ui/paint.gd"
const Rig=preload("res://actors/rig.gd")
const MAP=preload("res://art/route.png")
const SHOP=preload("res://art/counter.svg")
const BOB=preload("res://art/merchant.svg")
var touch_names=[]
var g
var p
var t=0
var held_id=""
var hits=[]
var pool=[]
var used=0
var flash_at=-500
var last_gallery=-1

func setup(game):
	g=game
	p=g.p
	for i in 6:
		var a=Rig.new()
		add_child(a)
		pool.append(a)
		a.hide()
	for j in 5:
		var hint=Control.new()
		hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
		hint.accessibility_name=g.keys.LABELS[j]
		var radius=32 if j==4 else 35
		hint.position=g.keys.CENTERS[j]-Vector2.ONE*radius
		hint.size=Vector2.ONE*radius*2
		add_child(hint)
		touch_names.append(hint)

func actor(h,x,y,s,m=0,age=0,dir=1):
	var a=pool[used]
	used+=1
	a.visible=true
	a.position=Vector2(x,y)
	a.scale=Vector2(s*dir,s)
	a.mouth=0
	a.role=0
	a.variant=0
	a.mood=0
	a.flash=0
	a.phase=0
	a.portrait=false
	a.title_pose=false
	a.smile=false
	a.modulate=Color.WHITE
	a.air=0
	a.walk=-1
	a.gun=-1
	a.shot_age=1000
	a.pose(h,p.d.skins[h] if h<4 and p.d.has("skins") and g.screen!="title" else 0,m,age,t,dir)
	return a

func click(pos):
	for b in hits:
		if b[0].has_point(pos):
			g.act(b[1])
			return

func update_actors():
	t=g.now
	used=0
	for hint in touch_names:hint.visible=g.screen=="play"
	match g.screen:
		"title":
			actor(0,155,298,4).title_pose=true
		"play":
			var a=actor(g.room.hero.h,68,29,1.12)
			a.portrait=true
			a.mood=g.room.hero.rig.mood
		"characters":
			for j in 4:
				var loop=(g.age+3200)%4500
				var m=0
				if j==g.selected:
					if loop<900:m=48+j
					elif loop>1750 and loop<1750+R.ms(44+j):m=44+j
				var a=actor(j,104+j*144,137,1.19,m,loop if loop<900 else loop-1750)
				a.modulate=Color.WHITE if j in p.d.heroes else Color("9692ac")
		"map":
			if g.theme<0:actor(p.d.hero,57,328,1.18)
			elif g.card_open:actor(p.d.hero,96,313,1.2)
			else:actor(p.d.hero,320+(g.stage-(R.LEVELS[g.theme].size()-1)*.5)*114,91+g.stage%2*25,.77)
		"skill":
			var id=[6,9,13,15][g.selected]
			var step=g.age%2100
			var render_id=0
			var frame=step-850
			if step<850:render_id=[188,45,190,191][g.selected]
			elif frame<R.ms(id):render_id=id
			var preview=actor(g.selected,206,210,1.8,render_id,step if step<850 else frame)
			preview.phase=0 if frame<R.moves[str(id)][2] else (1 if frame<R.moves[str(id)][2]+R.moves[str(id)][3] else 2)
			if g.selected==1 and step>850 and step<1600:preview.gun=5
			var target=actor(4,353,210,1.7,26 if step>=950 and step<1130 else 0,maxi(0,step-950),-1)
			target.flash=int(step>=950 and step<1017)


		"dialogue":
			var h=g.cards.speaker
			var a=actor(h,106,261,2.38)
			a.portrait=true
			a.mouth=g.cards.mouth
		"won":actor(p.d.hero,176,246,2.4,48+p.d.hero if g.age<R.ms(48+p.d.hero) else 0,g.age)
		"jack":
			var id=Rig.Motion.GALLERY[g.jack_index]
			var row=R.moves[str(id)]
			var dur=int(row[1])
			var elapsed=(t-g.gallery)%(maxi(dur,350)+360)
			var m=id if elapsed<dur else 0
			if id in [21,22,23,24,16,17,18,19,20]:m=0
			var figure=actor(0,317,237,2.7,m,elapsed)
			if id==22:figure.walk=t-g.gallery
			if id in [23,24]:
				figure.air=1 if id==23 else 3
				figure.position.y-=15
			if id in [1,2,3,4,5,6]:
				figure.phase=0 if elapsed<row[2] else (1 if elapsed<row[2]+row[3] else 2)
			if id in [16,17,18,19,20] and elapsed>=row[2]:
				figure.gun=id-16
				figure.shot_age=elapsed-row[2]
			if id==26:figure.mood=3 if m else 0
		"gallery":
			var id=g.sketch
			var pair=id in [62,63,64,65,66,67,68,69]
			var dur=3200 if id in [62,63] else R.ms(id)
			var e=(t-g.gallery)%(dur+450)
			for i in (2 if pair else 1):
				var m=id
				var a=e
				if id in [62,63]:
					m=62+(id+i)%2
					if e>=1250:
						m=69 if e<2150 else 64
						a=e-(1250 if e<2150 else 2150)
				var x=259+i*122 if pair else 320
				var dir=1 if i==0 or id in [66,67] else -1
				if id in [72,73]:dir=-1
				var b=actor(5 if id in [78,81] else 4,x,248,2.2,m if e<dur else 0,a,dir)
				b.role=i
				b.variant=i%2
				b.bubble=int((t-g.gallery)/(dur+450))%9
			if e<last_gallery:last_gallery=-1
			for event in {62:[[850,"shutter"]],63:[[850,"shutter"]],72:[[450,"knock"],[750,"knock"]],77:[[900,"wood"]],78:[[900,"shield"]],79:[[0,"clack"]],80:[[0,"metal"]],81:[[0,"jet"]]}.get(id,[]):
				if e>=event[0] and last_gallery<event[0]:g.mix.cue(event[1],3)
			last_gallery=e
	for i in range(used,pool.size()):pool[i].hide()

func hit(x,y,w,h,id):
	hits.append([Rect2(x,y,w,h),id])

func btn(x,y,w,h,txt,id,style=0,sz=12,sym=-1):
	if id!="" and id==held_id:y+=2
	var bg=["306898","ffbb36","157970","842e43","314256"][style]
	var edge=["8ccaf5","fff1a3","69ebbe","ff8b6b","627486"][style]
	var ink=[TEXT,"341e33",MINT,"ffb696","8291a8"][style]
	plate(x,y+3,w,h,DEEP,DEEP)
	plate(x,y,w,h,bg,edge)
	rect(x+4,y+2,w-8,1,"ffdb61" if style==1 else "ffffff18")
	rect(x+4,y+h-4,w-8,3,"d8782e" if style==1 else "0000002a")
	var pad=23 if sym>=0 else 0
	if sym>=0:icon(sym,x+19,y+h/2,ink)
	mid(txt,x+pad+3,y+(h-sz)*.5-2,w-pad-6,sz,ink)
	if id!="":hit(x,y,w,h,id)

func head(s,wallet=true):
	rect(0,0,640,53,"0c152efa")
	rect(0,52,640,2,"49638e")
	btn(12,9,70,32,"Geri","back",0,12,12)
	label(s,99,13,18)
	if wallet:money()

func money(x=493,y=10):
	plate(x,y,133,32,DEEP,"435779")
	coin(x+10,y+8)
	label(str(p.d.gold),x+29,y+7,13,GOLD)
	if p.slot!="main":label("TEST" if p.slot=="test" else "HİLE",x+88,y+9,10,MINT if p.slot=="test" else RED)

func _draw():
	hits.clear()
	match g.screen:
		"title":title()
		"map":world()
		"characters":characters()
		"developer":developer()
		"skill":skill()
		"badges":badges()
		"play":hud()
		"shop":shop()
		"settings":settings()
		"dialogue":dialogue()
		"gallery","jack":gallery()
		"won","lost":results()
		"pause","confirm","cheat":modal()
	if g.now<g.message_end or p.error:
		var y=58 if g.screen in ["characters","shop"] else 307
		plate(205,y,230,31,DEEP,MINT)
		mid("Kayıt hatası" if p.error else g.message,205,y+7,230,12,MINT)

func title():
	for i in 4:
		var x=int(fposmod(i*240+t*.008,865))-125
		for v in [[0,0,92,7],[16,-6,52,10],[36,-13,26,8]]:rect(x+v[0],62+i%3*35+v[1],v[2],v[3],"fff5dc56")
	var drift=roundi(3*sin(t*.0021))
	plate(292,14,318,99,"432039bc","672d38")
	draw_texture(TITLE,Vector2(292,14+drift))
	for k in 3:sparkle(318+112*k,30+int(6*sin(k+t*.004)),TEXT,2)
	plate(320,110,262,20,"5c263a","f8ac4b")
	mid("Y E Ş İ L   K R A L L I K",322,112,258,11,"fff1a1")
	btn(304,145,295,51,"Devam Et" if g.has_main else "Yeni Oyun","continue" if g.has_main else "new",1,20,13)
	var labels=["Dünya Haritası","Karakterler","Başarımlar","Ayarlar"]
	var keys=["quick/map","quick/characters","quick/badges","settings"]
	for j in 4:btn(304+j%2*151,206+j/2*45,144,37,labels[j],keys[j],2 if j<2 else 0,13)
	if g.has_main:btn(304,297,144,33,"Yeni Oyun","new",3,12)
	if OS.is_debug_build():btn(455,297,144,33,"Geliştirici","developer",0,11)
	if g.has_cheat:btn(16,310,152,31,"Hileli kayda dön","cheated",3,11)
	for j in 10:
		var x=32+(j*109)%236
		var v=posmod(t/18+j*61,150)
		sparkle(x,286-v,"ffdb73" if j%2 else MINT,2)

func developer():
	rect(0,0,640,360,"12132acb")
	plate(119,43,402,269,DARK,"628aa6")
	mid("Geliştirici",119,63,402,20)
	mid("Dört karakter ve 12.000 altınla ayrı kayıt",122,102,396,13,DIM)
	btn(162,140,316,48,"Test profilini aç","test",1,15,17)
	btn(162,200,153,39,"Skeçler","gallery",0,13)
	btn(325,200,153,39,"Diyalog","dialogue",0,13)
	btn(162,253,204,39,"Jack’in hareketleri","jack",2,13)
	btn(375,253,103,39,"Geri","title",0,12)

func world():
	draw_texture(MAP,Vector2(-g.scroll,21))
	for i in 5:
		var u=posmod(t/70+i*213,1170)-g.scroll-55
		rect(u,61+i%3*10,50,5,"fffcff70")
		rect(u+13,55+i%3*10,22,7,"fffcff70")
	if g.theme<0:
		for i in 7:island(i,92+153*i-g.scroll,126+(i%2)*42)
		rect(0,237,640,123,DARK)
		rect(0,237,640,2,"6585af")
		head("Dünya haritası")
		btn(221,58,200,32,"Yeşil Krallık","theme/0",1,13,13)
		if g.scroll>0:btn(6,122,28,42,"<","scroll/-293",0,18)
		if g.scroll<480:btn(606,122,28,42,">","scroll/293",0,18)
		plate(14,249,350,98,"246568",GOLD)
		if p.slot=="test":
			label("Antrenman",92,257,15,GOLD)
			btn(249,269,104,53,"Oyna","room",1,15,13)
		else:
			label("Yeşil Krallık",92,257,16,GOLD)
			btn(241,269,112,53,"Etaplar","theme/0",1,15,13)
		label(R.NAMES[p.d.hero],92,282,13,TEXT)
		label("%d / 3 tamamlandı"%p.d.done.filter(func(x):return str(x).begins_with("1-")).size(),92,308,11,MINT)
		btn(379,249,243,42,"Karakterler ve yükseltmeler","characters",2,12,17)
		btn(379,300,243,42,"Başarımlar","badges",0,13,18)
	else:
		var i=g.theme
		rect(0,53,640,307,"06142932")
		if i==0:
			cut(3,48,113,95,86)
			cut(4,488,83,75,102)
			cut(3,356,186,63,60)
			for u in range(130,490,12):
				var y=185+sin(u*.023)*21
				rect(u,y,19,9,"c48646")
				rect(u,y,14,3,"f3c67e")
		head(R.THEMES[i])
		var total=R.LEVELS[i].size()
		for j in total:
			var x=320+(j-(total-1)*.5)*114
			var y=106+j%2*25
			if j+1<total:
				stroke(x,y,x+114,y+(25 if j%2==0 else -25),DEEP,9)
				stroke(x,y,x+114,y+(25 if j%2==0 else -25),GOLD,4)
		for j in total:
			var x=320+(j-(total-1)*.5)*114
			var y=106+j%2*25
			disc(x,y,24,"372533")
			disc(x,y,21,GOLD if g.stage==j else DIM)
			disc(x,y,18,"278879" if g.stage==j else "324052")
			var unlocked=i==0 and p.unlocked(j+1)
			if unlocked and j>0 and g.age<900:
				var start=Vector2(x-114,106+(j-1)%2*25)
				var pt=start.lerp(Vector2(x,y),minf(1,g.age/850.))
				disc(pt.x,pt.y,5,MINT)
			icon(10 if i==0 and "1-"+str(j+1) in p.d.done else (9 if j==total-1 else (13 if unlocked else 8)),x,y-6,MINT if unlocked else R.HUES[i])
			mid("%d-%d"%[i+1,j+1],x-25,y+2,50,11)
			hit(x-35,y-34,70,68,"stage/"+str(j))
		if not g.card_open:
			rect(0,253,640,107,"20555a")
			rect(0,253,640,3,"71d5b1")
			mid("Bir etap seç",0,265,640,16,GOLD)
			btn(107,299,204,38,"Karakterler","characters",2,13,17)
			btn(327,299,204,38,"Başarımlar","badges",0,13,18)
			return
		plate(28,185,584,162,"215966",GOLD)
		plate(42,200,107,132,"243d56","53728a")
		mid(R.NAMES[p.d.hero],42,206,107,13,MINT)
		label("%d-%d   %s"%[i+1,g.stage+1,R.LEVELS[i][g.stage]],166,200,18,GOLD)
		var record=p.d.stats.get("%d-%d"%[i+1,g.stage+1])
		var best="Süre  ––:––     Düşman  –     Kutu  –     Sır  –" if not record else "Süre  %s    Düşman  %d    Kutu  %d    Sır  %d"%[R.time_text(record[0]),record[1],record[4],record[5]]
		label(best,166,232,12,DIM)
		var cond="Hikâye açıldığında oynanabilir." if not i and not g.stage else "Önce %d-%d etabını tamamla."%([i+1,g.stage] if g.stage else [i,R.LEVELS[i-1].size()])
		var open=i==0 and p.unlocked(g.stage+1)
		if open:cond=["Festival yolu   •   20 düşman","Bob’un dükkânı   •   26 düşman","32 düşman   •   Ahşap Muhafız"][g.stage]
		label(cond,166,257,12,TEXT)
		btn(166,291,211,34,"Karakter ve kostüm","characters",2)
		btn(389,291,198,34,"Oyna" if open else "Kilitli","green" if open else "",1 if open else 4,13,13 if open else 8)

func island(i,x,y):
	var color=R.HUES[i]
	if x< -75 or x>720:return
	if i==5:y+=int(sin(t*.003)*4)
	rect(x-36,y,72,4,"593d4b")
	match i:
		0:
			rect(x-11,y-27,22,27,"f4d594")
			for j in range(15):rect(x-j,y-41+j,2*j+1,1,"cd4c4b")
			for j in 4:
				var a=t*.0012+j*PI*.5
				stroke(x,y-28,x+cos(a)*22,y-28+sin(a)*22,TEXT,4)
		1:
			for j in 3:
				rect(x-25+17*j,y-25+j*4,13,27-j*4,"3c5569")
				rect(x-27+17*j,y-28+j*4,17,8,DIM)
		2,4:
			for j in 3:
				var a=x-27+j*23
				for k in range(18):rect(a-k,y-35+j%2*11+2*k,2*k+1,2,"e5feff" if k<7 else color)
		3:
			for k in 36:rect(x-6-k,y-35+k,12+2*k,1,"3c3049" if k>8 else color)
			for k in 4:
				var a=(t/75+k*9)%32
				rect(x+a*.5,y-34-a,6,6,"fca790a0")
		5:
			plate(x-30,y-34,62,24,"47527c",color)
			rect(x-2,y-43,29,10,color)
			rect(x-24,y-27,22,4,TEXT)
		6:
			rect(x-34,y-20,68,6,DIM)
			plate(x-16,y-37,32,37,"566894",TEXT)
			rect(x-8,y-31,16,22,MINT)
	icon(10 if "1-3" in p.d.done else 13,x+36,y-10,TEXT) if i==0 else icon(8,x+36,y-10,TEXT)
	plate(x-67,y+24,134,29,DARK,color)
	mid(R.THEMES[i],x-64,y+31,128,11,color)
	hit(x-68,y-47,136,101,"theme/"+str(i))



func characters():
	rect(0,0,640,360,"394996")
	for i in 10:
		for j in 4:icon(15,i*84+int(j%2)*41,j*82+78,"ffffff0c")
	head("Karakterler")
	var h=g.selected
	var locked=h not in p.d.heroes
	for i in 4:
		var x=37+i*144
		var chosen=h==i
		plate(x-2,60,137,114,DEEP,DEEP)
		plate(x,62,133,108,"1798cc" if chosen else ("344361" if i in p.d.heroes else "3b3b50"),GOLD if chosen else "6c79a6")
		rect(x+3,65,127,13,"ffffff13")
		rect(x+4,140,125,27,"151b32ce")
		mid(R.NAMES[i].to_upper(),x+4,144,125,13)
		if i not in p.d.heroes:
			icon(8,x+17,82,DIM)
			label(R.THEMES[[0,1,4,5][i]],x+32,67,9,DIM)
		elif i==p.d.hero:
			disc(x+17,81,12,DARK)
			icon(10,x+17,81,MINT)
		hit(x,62,133,110,"hero/"+str(i))
	for i in 5:
		var x=37+i*115
		plate(x,181,108,55,"16777b" if i==g.category else "394973",GOLD if i==g.category else "737eaa")
		hit(x,181,108,55,"cat/"+str(i))
		perk([[0,1,2,3,4],[0,5,6,1,7],[0,1,3,9,7],[0,1,2,8,7]][h][i],x+17,200)
		mid(R.TYPES[h][i],x+31,192,72,10,TEXT)
		for j in 4:rect(x+8+j*24,218,20,10,"93ee50" if j<p.d.up[h][i] else "111327")
	var idx=g.category
	var n=p.d.up[h][idx]
	var vals=R.STATS[h][idx]
	plate(13,245,614,104,DARK,"687fa3")
	if not locked:
		label("Kostüm  %d / 2"%(p.d.skins[h]+1),31,255,10,DIM)
		btn(28,277,164,30,"‹  "+(R.SKINS[h] if p.d.skins[h] else "Klasik")+"  ›","skin",0,11)
	else:label(["","Kanalizasyonda açılır","Buz Dağları’nda açılır","Gökyüzü Filosu’nda açılır"][h],28,272,12,DIM)
	var unit="%" if idx==4 and h else ""
	label("Kademe  %d / 4"%n,221,255,11,DIM)
	label("%s%d  →  %s%d"%[unit,vals[n],unit,vals[mini(4,n+1)]],219,275,18,GOLD)
	btn(394,256,212,47,"Kilitli" if locked else ("En yüksek" if n==4 else "Yükselt   %d altın"%R.PRICES[n]),"" if locked or n==4 else "upgrade",4 if locked or n==4 else 1,13)
	label(instruction(h),31,318,11,TEXT)
	btn(405,310,192,28,"Yeteneği önizle","skill",2,11,13)

func instruction(h):
	return ["Yumruğu 1,20 sn tutup bırak.","Ateşi tut. Şarjör 1,5 sn içinde dolar.","Yumruğu 0,55 sn tutup bırak.","Havada zıplamayı en çok 1,5 sn tut."][h]

func skill():
	rect(0,0,640,360,"1017337e")
	deck(0,210,640,104)
	plate(58,230,524,110,DARK,GOLD)
	mid(["Enerji yumruğu","Enerji tüfeği","Balta dönüşü","Jet alevi"][g.selected],58,241,524,18,GOLD)
	mid(instruction(g.selected),63,270,514,13)
	btn(241,296,158,30,"Kapat","back",2)

func badges():
	rect(0,0,640,360,DARK)
	head("Başarımlar")
	for i in 4:
		var y=72+i*63
		plate(27,y,586,54,"1e304d","425980")
		label(R.COUNTERS[i],43,y+10,12)
		label(str(p.d.counts[i]),43,y+28,11,MINT)
		for j in 3:
			var v=R.GOALS[i][j]
			var ok="%d-%d"%[i,v] in p.d.badges
			var x=219+j*126
			icon(18 if ok else 8,x,y+27,GOLD if ok else DIM)
			label(str(v),x+18,y+17,14,GOLD if ok else DIM)
	if p.slot=="cheat":mid("Hileli profilde başarımlar kapalı",0,328,640,11,RED)

func settings():
	rect(0,0,640,360,"18334bee")
	head("Ayarlar",false)
	for j in 3:
		var v=p.options[["music","effects","voice"][j]]
		var x=19+j*204
		mid(["Müzik","Efekt","Karakter sesi"][j],x,62,188,13,TEXT)
		btn(x,85,39,34,"−","volume/%d/-5"%j,0,17)
		rect(x+49,109,90,6,DEEP)
		rect(x+49,109,v*.9,6,MINT)
		mid("%%%d"%v,x+45,84,98,13)
		btn(x+149,85,39,34,"+","volume/%d/5"%j,0,17)
	var keys=["vibrate","shake","subtitles","meter","buttons","opacity","fps","effects_full"]
	var labels=["Titreşim","Kamera sarsıntısı","Altyazılar","Performans paneli","Tuş boyutu","Tuş görünürlüğü","FPS sınırı","Grafik efektleri"]
	for i in 8:
		var key=keys[i]
		var v=p.options[key]
		var value="Açık" if v else "Kapalı"
		if i in [4,5]:value="%%%d"%v
		if i==6:value=str(v)
		if i==7:value="Tam" if v else "Sade"
		btn(19+305*(i%2),132+i/2*41,289,34,labels[i]+"     "+value,"option/"+key,2 if v else 0,12)
	label("Fırlatma",19,308,13)
	for i in 3:btn(113+167*i,299,156,38,["Kısa   1×","Orta   1,5×","Uzun   2×"][i],"range/"+str(i),1 if p.options.range==i else 0,13)

func hud():
	var room=g.room
	var hero=room.hero
	plate(9,9,33,33,DARK,"6d78a0")
	icon(11,25,25)
	var health=clampf(hero.hp/p.stat(0),0.,1.)
	plate(65,15,157,21,TEXT,DARK)
	plate(69,17,151,17,"4b2739",DEEP)
	for j in 13:
		var c=Color("3cbb14").lerp(Color("ecff2c"),j/12.) if health>.2 else Color("ed312f").lerp(Color("ffb142"),j/12.)
		rect(87,19+j,130*health,1,c)
	disc(68,29,24,DEEP)
	disc(68,29,22,"82cb23" if health>.2 else RED)
	disc(68,29,19,"243652")
	for j in 2:
		var x=110+j*34
		plate(x-15,40,30,29,"14152ddc","463349")
		var yes=p.d.heart if j==0 else p.d.potion
		if yes:item_art(5+j,x,54,.72)
		else:icon(5+j,x,54,"737288")
	var w=p.d.weapon
	if w>=0:
		plate(163,40,86,29,"16152adf","59374b")
		item_art(7 if w==5 else w,185,55,.73)
		label(str(p.d.ammo[w] if w<5 else hero.mag),209,45,13,TEXT)
		if p.weapons().size()>1:label("›",237,42,16,GOLD)
	if hero.reload_at>=0:
		rect(163,71,86,4,DEEP)
		rect(163,71,86*(room.n-hero.reload_at)/1500.,4,GOLD)
	plate(460,13,106,25,"231a30ed",DEEP)
	emblem(463,25,1.08+maxf(0.,1.-(room.n-room.coin_at)/225.)*.19)
	label(str(p.d.gold).pad_zeros(6),489,17,12,GOLD)
	plate(575,11,52,29,DARK,RED if p.slot=="cheat" else "53668b")
	mid("HİLE",575,17,52,11,RED if p.slot=="cheat" else TEXT)
	if p.slot=="test":
		plate(395,14,43,21,DARK,"53668b")
		mid("TEST",395,18,43,9,MINT)
	if room.green:
		var b=room.green.boss
		if b and b.available:
			mid("WOODEN GUARDIAN",298,41,254,12,GOLD)
			plate(301,59,248,15,DEEP,TEXT)
			rect(305,63,240*b.hp/R.TARGETS.oak.hp,7,RED)
		elif not b:
			plate(304,45,115,23,DARK,"57405c")
			mid("%s   •   %d / %d"%[p.d.stage,p.d.run[1],[20,26,32][room.stage_no-1]],287,48,151,12,GOLD)
	if hero.chain>1:
		plate(278,16,85,24,DARK,GOLD)
		mid("%d vuruş"%hero.chain,278,20,85,12,GOLD)
	for i in 5:
		var q=g.keys.CENTERS[i]
		var passive=i==4 and (w<0 or w==5 and hero.reload_at>=0)
		var pressed=g.keys.down[i] and not passive
		var color="ecf6ff70" if passive else (GOLD if pressed else "fffdf2ec")
		var radius=(22 if i==4 else 29)*g.keys.size_factor
		var ink=Color(color)
		ink.a*=p.options.opacity*.01
		color=ink
		var tint=Color("10173263" if passive else ("11243de3" if pressed else "121b3299"))
		tint.a*=p.options.opacity*.01
		disc(q.x,q.y,radius,tint)
		if pressed:draw_arc(q,radius,0,TAU,36,Color(GOLD),2)
		if i<2:
			var direction=i*2-1
			rect(q.x-11,q.y-5,22,10,color)
			for j in 13:rect(q.x+direction*j,q.y-13+j,2,27-j*2,color)
		elif i==2:
			for j in 9:
				var u=q+Vector2.from_angle(j*TAU/9)*15
				stroke(u.x,u.y,q.x+(u.x-q.x)*.8,q.y+(u.y-q.y)*.8,color,2)
			icon(15,q.x,q.y,color)
		else:icon(14 if i==3 else 16,q.x,q.y,color)

	if room.knock>=0 and room.n-room.knock>=550:rect(0,0,640,360,"151531a0")
	if hero.death>=0:mid("Yenildin",190,116,260,27,RED)

func shop():
	draw_texture_rect(SHOP,Rect2(0,0,640,360),false)
	mid("Hoş geldin!" if g.age<850 else "Bob’un dükkânı",232,9,176,17,"4b2630")
	money()
	mid("16",203,89,36,17,"472e35")
	mid("KAYIP",22,234,47,10,"784930")
	var nap=g.age>850 and g.age%4000<3500
	var breath=sin(g.age*.004)*1.65
	var angle=-.11 if not nap else -.20
	var origin=Vector2(106,221+breath+(5 if nap else 0))
	draw_set_transform(origin,angle)
	draw_texture_rect(BOB,Rect2(-27,-86,140,120),false)
	if g.mix.voice.playing and not nap:
		disc(65,-6,4+(g.age/55)%2,"5e2428")
		rect(62,-5,6,2,"f09871")
	for pt in [Vector2(46,-32),Vector2(79,-34)]:
		if nap or (g.age+2880)%3500<70:
			draw_arc(pt-Vector2(0,3),9,.5,PI-.5,15,Color("412332"),2.7,true)
		else:
			draw_rect(Rect2(pt-Vector2(2.75,7),Vector2(5.5,14)),Color(DEEP))
			disc(pt.x+1,pt.y-4,1.2,TEXT)
	draw_set_transform(Vector2.ZERO)
	if nap:
		label("z",213,171+breath,12,TEXT)
		label("Z",221,155+breath,16,TEXT)
		label("Z",233,137+breath,19,TEXT)
	for i in 3:
		var v=fmod(g.age*.001+i*.33,1.)
		draw_arc(Vector2(221+i*4+sin(v*6)*2,264-v*20),3.4,-1,1,7,Color(1,1,.86,(1.-v)*.65),1.6,true)
	for j in 7:
		var x=271+89*(j%4)
		var y=122+84*(j/4)
		if not p.stocked(j):
			icon(8,x+39,y+26,DIM)
			mid("Kilitli",x,y+52,79,12,DIM)
			continue
		var full=(j==5 and p.d.heart) or (j==6 and p.d.potion)
		mid(R.ITEMS[j],x,y,79,10,TEXT)
		item_art(j,x+39,y+31,1.12)
		if j<5:label("×%d"%R.STOCK[j],x+53,y+36,9,"fcd993")
		btn(x+3,y+49,73,23,"Yuva dolu" if full else str(R.COST[j])+" altın","buy/"+str(j),4 if full else 1,10)
		hit(x,y,79,73,"buy/"+str(j))
	# An oak-leaf seal on the unoccupied bay, not an additional product.
	disc(579,243,24,"392430")
	disc(579,243,22,"90502f")
	disc(579,243,20,"412331")
	stroke(579,256,579,230,"ecb655",3)
	for i in [-1,1]:
		stroke(579,243,569 if i<0 else 589,233,"ecb655",3)
		stroke(579,250,569 if i<0 else 589,240,"ecb655",3)
	btn(505,294,115,39,"Çıkış","exit",2,15,13)
	if g.shop_exit>=0:rect(0,0,640,360,"10122d88")

func modal():
	rect(0,0,640,360,"0b1026ac")
	var confirm=g.screen=="confirm"
	var paused=g.screen=="pause"
	plate(154,40 if not confirm else 89,332,280 if not confirm else 181,DARK,"637ead")
	if confirm:
		mid("Yeni oyun başlatılsın mı?",163,110,314,19)
		mid("Mevcut ana kayıt silinecek.",155,150,330,14,DIM)
		btn(178,191,129,43,"Vazgeç","title")
		btn(324,191,139,43,"Sil ve başla","fresh",3)
	elif paused:
		mid("Duraklatıldı",154,59,332,20)
		for i in 5:btn(193,94+i*43,254,36,["Devam","Ayarlar","Tekrar oyna","Harita","Ana menü"][i],["play","settings","retry","map","title"][i],1 if i==0 else 0,14)
	else:
		mid("Hileler",154,52,332,19)
		mid("Ayrı kayıt  •  Başarımlar kapalı",154,79,332,11,DIM)
		var labels=["+1.000 altın","Tam can","Ölümsüzlük    "+("Açık" if p.d.immune else "Kapalı"),"Sınırsız mühimmat    "+("Açık" if p.d.infinite else "Kapalı")]
		for i in 4:btn(189,104+i*39,262,32,labels[i],"mod/"+str(i))
		btn(216,264,208,36,"Oyuna dön","play",2)

func dialogue():
	var c=g.cards
	rect(0,0,640,27,DEEP);rect(0,334,640,26,DEEP)
	if c.visible_skip:btn(548,15,76,35,"Atla","skip")
	if c.elapsed<60 or c.closing>50:return
	plate(34,207,572,111,DARK,"d99751")
	disc(102,262,48,"4f6680")
	disc(102,262,45,"283553")
	label("Bob" if c.speaker==6 else R.NAMES[c.speaker],168,222,16,GOLD)
	label(c.line.substr(0,c.shown),168,254,16,TEXT,0,400)
	if c.shown>=c.line.length() and t/350%2==0:icon(13,579,293,GOLD)

func gallery():
	head("Hareket arşivi",false)
	deck(0,248,640,112)
	plate(134,273,372,69,DARK,"47688c")
	if g.screen=="jack":
		var id=Rig.Motion.GALLERY[g.jack_index]
		mid("%02d / %02d     •     %d ms"%[g.jack_index+1,Rig.Motion.GALLERY.size(),R.ms(id)],134,280,372,11,MINT)
		mid(R.moves[str(id)][0],140,302,360,14,TEXT)
		btn(50,278,66,54,"<","pose/-1",2,20)
		btn(524,278,66,54,">","pose/1",2,20)
		return
	mid("%02d / 30"%(g.sketch-51),134,280,372,11,MINT)
	mid(R.moves[str(g.sketch)][0],140,302,360,14,TEXT)
	btn(50,278,66,54,"<","sketch/-1",2,20)
	btn(524,278,66,54,">","sketch/1",2,20)

func results():
	var won=g.screen=="won"
	rect(0,0,640,360,"101432aa")
	plate(76,25,488,312,DARK,"ffcf63" if won else RED)
	mid(("Test tamamlandı" if p.d.stage==R.LAB else ("Yeşil Krallık tamamlandı" if p.d.stage=="1-3" else "Etap tamamlandı")) if won else "Yenildin",76,41,488,22,GOLD if won else RED)
	if not won:icon(8,176,186,RED)
	mid("Test odası" if p.d.stage==R.LAB else p.d.stage+"  "+R.LEVELS[0][g.room.stage_no-1],93,83,166,15,MINT)
	if won and p.d.stage=="1-3":
		mid("78 düşman   •   1 boss",80,237,195,12,GOLD)
	var stats=p.d.run
	for i in 5:
		var val=[R.time_text(stats[0]),stats[1],stats[2],stats[3],"Bayrak" if p.d.flag else "Giriş"][i]
		label(["Süre","Yenilen düşman","Toplanan altın","En uzun kombo","Dönüş noktası"][i],279,92+32*i,12,DIM)
		label(str(val),428,91+32*i,13,TEXT,2,94)
	btn(107,269,198,44,"Tekrar oyna","retry",1,14)
	btn(331,269,198,44,"Harita" if won else "Ana menü","map" if won else "title",2,14)


var hud_state=[]
func refresh():
	if g.screen!="play":
		hud_state.clear()
		queue_redraw()
		return
	var room=g.room
	var h=room.hero
	var boss=room.green.boss if room.green else null
	var state=[room.n/50 if room.n-room.coin_at<225 else -1,p.d.run[1],boss.hp if boss else -1,room.get_instance_id(),h.hp,h.chain,h.mag,h.death,p.d.weapon,p.d.gold,
		p.d.heart,p.d.potion,p.d.ammo.duplicate(),g.keys.down.duplicate(),p.slot,
		room.knock>=0 and room.n-room.knock>=550,g.now<g.message_end,g.message,p.error,h.reload_at]
	if state!=hud_state or h.reload_at>=0:
		hud_state=state
		queue_redraw()

func perk(k,x,y):
	var patterns=[
	[".rr.rr.","rwrrrrr","rrrrrrr",".rrrrr.","..rrr..","...r..."],
	["..wwww.",".wswsww",".wwwwww","wwsssss","wwwwww.",".sss..."],
	["....ww.","....ww.","...wsw.","ggwwwww",".wwwwww","..sssss"],
	["...g...","..ggg..",".ggggg.","..www..",".wwsww.",".wwwww.","..ssw.."],
	[".b...b.","..www..","bwwswwb",".wwwww.","b.sws.b","..bbb.."],
	["....bb.","sssssss","sbbbbbw","..ss...","..s...."],
	[".g.g.g.","gwgwgwg","ggggggg","sssssss","ggggggg"],
	["s.....s","swsssws","swwwwss",".sswss.",".swwws.","..sss.."],
	["..sss..",".swwss.",".swbss.",".sssss.",".ggggg.","..rgr..","...r..."],
	["..bb.ss",".b..gws","...g.ww","..g...s",".g...b.","g..bb.."]]
	var colors={"r":RED,"g":GOLD,"b":MINT,"s":"8396b1","w":"fff9e2"}
	var rows=patterns[k]
	for pass_no in 2:
		for j in rows.size():
			for i in rows[j].length():
				var c=rows[j][i]
				if c!=".":rect(x+i*3-11+pass_no,y+j*3-11+pass_no,5-2*pass_no,5-2*pass_no,DEEP if pass_no==0 else colors[c])
