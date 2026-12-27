extends Node2D
const R=preload("res://data/rules.gd")
const DARK="10172f"
const DEEP="0b1024"
const TEXT="fff4d7"
const DIM="a2bdd2"
const GOLD="ffce53"
const MINT="67f1da"
const RED="ff5960"
const SKY=preload("res://art/sunset.png")
const TOWN=preload("res://art/grove.png")
const FLOOR=preload("res://art/grass.png")
const OAK=preload("res://art/oak.png")
const FENCE=preload("res://art/fence.png")
const TITLE=preload("res://art/title.png")
const COIN=preload("res://art/coin.png")
var font

func rect(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),round(w),round(h)),Color(c))

func stroke(x,y,x2,y2,c,width=1):
	draw_line(Vector2(round(x),round(y)),Vector2(round(x2),round(y2)),Color(c),width)

func label(s,x,y,size=11,c=TEXT,align=0,w=0,bold=true):
	if not font:
		font=FontVariation.new()
		font.base_font=ThemeDB.fallback_font
		font.variation_embolden=.6
	draw_set_transform(Vector2.ZERO,0,Vector2(.5,.5))
	var f=font if bold else ThemeDB.fallback_font
	var tw=0.0
	if w:tw=f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size*2).x
	if w and tw>w*2:size=floori(size*w*2/tw)
	var l=w if w else 1
	draw_string(f,Vector2(round(x*2),round(y*2+size*2)),str(s),align,l*2 if w else -1,size*2,Color(c))
	draw_set_transform(Vector2.ZERO)

func mid(s,x,y,w,size=11,c=TEXT):
	label(s,x,y,size,c,HORIZONTAL_ALIGNMENT_CENTER,w)

func plate(x,y,w,h,c=DARK,edge="476088",cut=4):
	rect(x+cut,y,w-cut*2,h,edge)
	rect(x,y+cut,w,h-cut*2,edge)
	rect(x+2,y+2,w-4,h-4,c)
	rect(x+cut,y+1,w-cut*2,h-2,c)
	rect(x+1,y+cut,w-2,h-cut*2,c)

func coin(x,y,t=0):
	var spin=int(t/76.)%10
	var w=[7,6,5,3,1,2,3,5,6,7][spin]
	var cx=x+6
	rect(cx-w-1,y+3,2*w+2,10,"5d3518")
	rect(cx-w+1,y+1,2*w-2,14,"7d4018")
	rect(cx-w,y+3,2*w,10,"faaf1b")
	if w>=4:
		rect(cx-w+1,y+2,2*w-2,11,"ffdb36")
		rect(cx-w+2,y+3,2*w-4,10,"db8417")
		rect(cx-w+1,y+2,w,2,"fff8b5")
		draw_texture_rect_region(COIN,Rect2(cx-3,y+4,6,8),Rect2(0,0,6,8))
		rect(cx-1,y+5,2,6,"fff5a4")
	if spin==0:sparkle(cx+4,y+2,TEXT,2)

func sparkle(x,y,c=TEXT,k=3):
	rect(x-k,y,2*k+1,1,c)
	rect(x,y-k,1,2*k+1,c)

func sky(t,cam=0):
	draw_texture(SKY,Vector2(-int(cam*.12),0))
	draw_texture(TOWN,Vector2(-int(cam*.4),0))
	for i in 28:
		var x=(i*137+int(t/(88+i)))%670-15
		var y=91+(i*91)%162+int(sin(t*.001+i)*6)
		rect(x,y,2,1,"ffedaf")
		if (t/100+i)%33==0:sparkle(x,y,"fff4cd",2)

func deck(x,y,w,h=104):
	for i in range(0,w,192):
		var bw=mini(192,w-i)
		draw_texture_rect_region(FLOOR,Rect2(x+i,y,bw,h),Rect2(0,0,bw,h))

func icon(i,x,y,c=TEXT):
	# Item atlas in logical coordinates, centered at x/y.
	match i:
		0:
			for j in 4:
				draw_set_transform(Vector2(x,y),j*PI/2)
				rect(-1,-9,3,9,"c1f7ff");rect(1,-6,2,5,"6c95c0")
			draw_set_transform(Vector2.ZERO)
			rect(x-1,y-1,3,3,DARK)
		1:
			rect(x-3,y-2,15,4,"d8f6ff");rect(x-3,y+1,12,2,"80aadd")
			rect(x-11,y-1,8,3,"ec9661");rect(x-5,y-5,2,10,GOLD)
		2,3,4,7:
			var l=9 if i==2 else 15
			rect(x-l,y-5,2*l,6,"b3d0ea" if i!=4 else "9bb762")
			rect(x-l+3,y-3,12,3,"496287")
			rect(x-l+1,y,5,7,"9a695a")
			rect(x+l-3,y-4,6,3,MINT if i==7 else GOLD)
			if i!=2:rect(x-2,y,5,6,"7596ac")
			if i==4:rect(x-l-2,y-7,6,11,"658c5e")
		5:
			for j in 8:rect(x-8+j,y-2+j,17-2*j,2,c if c!=TEXT else RED)
			for j in [-7,1]:rect(x+j,y-5,7,4,c if c!=TEXT else RED)
			rect(x-5,y-4,3,2,TEXT)
		6:
			rect(x-3,y-8,7,5,"d8ffff")
			rect(x-4,y-9,9,3,"e09a45")
			rect(x-6,y-3,13,10,"c4f6ff")
			rect(x-4,y,9,6,c if c!=TEXT else "a949f0")
			rect(x-4,y-2,2,4,TEXT)
		8:
			rect(x-5,y-8,10,9,c);rect(x-3,y-6,6,6,DARK)
			rect(x-7,y-2,14,10,c);rect(x-1,y,2,5,DARK)
		9:
			plate(x-10,y-7,20,15,"4f6192",c,2)
			rect(x-6,y-3,4,3,RED);rect(x+2,y-3,4,3,RED)
			rect(x-5,y+3,10,2,DEEP)
		10:
			stroke(x-7,y,x-2,y+5,c,3);stroke(x-2,y+5,x+7,y-5,c,3)
		11:
			for k in [-5,0,5]:rect(x-8,y+k,16,2,c)
		12,13:
			var signum=1 if i==13 else -1
			for j in 10:rect(x+(j-5)*signum,y-10+j,3,21-2*j,c)
		14:
			for j in 10:rect(x-j,y-11+j,2*j+1,1,c)
			rect(x-4,y-2,9,12,c)
		15:
			rect(x-9,y-7,17,13,c);rect(x-5,y+4,10,6,c)
			for j in range(-6,7,4):rect(x+j,y-8,1,7,DARK)
			rect(x+3,y-1,7,5,c)
		16:
			draw_arc(Vector2(x,y),10,0,TAU,12,Color(c),2)
			stroke(x-13,y,x+13,y,c,2);stroke(x,y-13,x,y+13,c,2)
			rect(x-2,y-2,5,5,c)
		17:
			rect(x-5,y-7,10,9,c);rect(x-9,y+4,18,5,c);rect(x-6,y+2,12,3,c)
		18:
			rect(x-7,y-8,14,9,c);rect(x-3,y+1,6,6,c);rect(x-6,y+6,12,2,c)
			for j in [-11,7]:rect(x+j,y-6,4,5,c)

func flag(x,y,age,t):
	rect(x-3,y-69,6,69,DEEP)
	rect(x-2,y-68,2,68,DIM)
	rect(x-4,y-73,8,6,GOLD)
	var rise=clampf(age/450.,0,1)
	for j in 31:
		var v=y-29-int(38*rise)+int(sin(t*.006+j*.18)*2)
		rect(x+3+j,v,1,17-abs(j-19)/3,RED if not rise else MINT)
	if age>=0 and age<800:sparkle(x,y-76,GOLD,6)


func disc(x,y,rad,c):
	draw_circle(Vector2(x,y),rad,Color(c))

func emblem(x,y,sz=1.0):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*sz)
	for a in [[17,"381b25"],[16,"ffdd69"],[14,"d38d29"],[12,"ffe986"],[11,"ebb83e"]]:disc(0,0,a[0],a[1])
	for j in range(8):
		var v=Vector2.from_angle(j*TAU/8)*14
		rect(v.x-1,v.y-1,2,2,"ffffbb")
	for q in [1,0]:
		var c="ad6222" if q else "fffbc5"
		for k in range(7):
			rect(-k,k-6+q,1,1,c)
			rect(k,k-6+q,1,1,c)
		rect(-5,1+q,2,5,c);rect(4,1+q,2,5,c);rect(-4,1+q,9,2,c)
		rect(-1,-3+q,3,10,c)
	draw_set_transform(Vector2.ZERO)

func item_art(i,x,y,sz=1.):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*sz)
	match i:
		0:
			for j in 4:
				draw_set_transform(Vector2(x,y),.36+PI*j/2,Vector2.ONE*sz)
				draw_colored_polygon(PackedVector2Array([Vector2(-8,-5),Vector2(3,-17),Vector2(6,-16),Vector2(4,-8),Vector2(7,-3),Vector2(2,4)]),Color(DEEP))
				draw_colored_polygon(PackedVector2Array([Vector2(-6,-4),Vector2(4,-15),Vector2(2,-7),Vector2(5,-3),Vector2(1,2)]),Color("acc7df"))
				stroke(-5,-5,4,-15,TEXT,2)
			disc(0,0,5,"5d7d9a");disc(0,0,3,DARK)
		1:
			draw_set_transform(Vector2(x,y),-.48,Vector2.ONE*sz)
			plate(-19,-4,13,8,"794638",DEEP,2)
			for j in 3:rect(-17+j*4,-3,2,6,"d58659")
			draw_colored_polygon(PackedVector2Array([Vector2(-6,-6),Vector2(24,-4),Vector2(9,5),Vector2(-6,5)]),Color(DEEP))
			draw_colored_polygon(PackedVector2Array([Vector2(-5,-4),Vector2(20,-3),Vector2(8,3),Vector2(-5,3)]),Color("afc1d7"))
			stroke(-5,2,8,2,TEXT,2);stroke(7,2,19,-3,TEXT,2)
			plate(-8,-8,5,16,GOLD,DEEP,1)
		2,3,4,7:
			var big=i==4
			var s=11 if i==2 else 21
			var a=6 if big else 4
			plate(-s,-a-3,2*s,2*a+3,"73804a" if big else "4f5974",DEEP,2)
			rect(-s+2,-a-2,s*2-5,2,"ced779" if big else "b6cbe1")
			plate(-s+3,a-1,8,10,"964939",DEEP,1)
			rect(-s+4,a,3,7,"e28b4c")
			rect(s-5,-a-2,3,2*a+1,GOLD);rect(s,-4,5,5,DARK)
			rect(-s+4,-a-1,7,2,"fff7d8")
			if i!=2:
				plate(-4,a-1,9,9,"515775",DEEP,1)
				rect(-3,-a-6,10,4,DEEP)
				rect(-2,-a-5,6,2,MINT if i==7 else RED)
				for j in 4:rect(j*3,-3,2,4,DEEP)
			if big:plate(-23,-11,8,17,"8f9947",DEEP,2)
		5:
			for j in [-6,6]:
				disc(j,-4,9,DEEP);disc(j,-4,8,"ac1b41")
			for k in 13:rect(k-14,k,29-2*k,3,DEEP)
			for k in 13:rect(k-13,k-1,27-2*k,3,"bf1d43")
			for j in [-6,6]:disc(j,-4,7,"ff4257")
			for k in 12:rect(k-12,k-2,24-2*k,2,"ff4257")
			rect(-10,-8,5,3,TEXT);rect(-11,-5,3,2,TEXT);rect(5,-9,4,2,"ff8a8c")
		6:
			disc(0,4,12,DEEP);disc(0,4,10,"dffcff")
			plate(-5,-13,10,12,"bfdced",DEEP,2);rect(-3,-7,6,5,"e8faff")
			plate(-6,-17,12,7,"de7f3e",DEEP,1)
			disc(0,5,8,"be2d57");rect(-7,2,15,4,"fc4063")
			rect(-5,0,11,2,"ff91b1");rect(-7,2,3,5,"ffffff")
	draw_set_transform(Vector2.ZERO)


func board(x,y,w,h,angle):
	draw_set_transform(Vector2(x,y),angle)
	var a=w*.5
	var b=h*.5
	for layer in [[3,"261516"],[1.5,"6d3720"],[0,"bf803b"]]:
		var v=layer[0]
		var points=PackedVector2Array([Vector2(-a-v,-b),Vector2(-a+4,-b-1-v),Vector2(-a+13,-b-v),Vector2(a-7,-b-v),
		Vector2(a,-b+1-v),Vector2(a+v,-b+5),Vector2(a+v,-2),Vector2(a-4+v,0),Vector2(a+v,1),Vector2(a+v,b-1+v),
		Vector2(a-12,b+v),Vector2(-a+2,b+v),Vector2(-a-v,b-2),Vector2(-a-v,4),Vector2(-a+5-v,2),Vector2(-a-v,1)])
		draw_colored_polygon(points,Color(layer[1]))
	rect(-a+1,-b+1,w-4,1,"f6c268")
	rect(-a+2,b-3,w-4,2,"91502a")
	for j in range(1,int(h/15.)+1):
		var yy=-b+j*14
		if yy>b-5:break
		stroke(-a+1,yy,a-2,yy-1,"955627")
		stroke(-a+4,yy+1,a-3,yy,"e9a34d")
	for j in range(int(w*.21)):
		var xx=-a+3+(j*37)%int(w-16)
		var yy=-b+3+(j*11)%int(h-8)
		rect(xx,yy,4+(j*7)%9,1,"a26231" if j%2 else "d99446")
	for sx in [-1,1]:
		var px=(a-5)*sx
		for py in [-b+5,b-6]:
			disc(px,py,1.65,"593123")
			rect(px-1,py-1,1,1,"eac088")
	draw_set_transform(Vector2.ZERO)


const CAST=preload("res://art/castle.png")
const CUTS=[Rect2(14,0,505,484),Rect2(548,26,445,431),Rect2(1016,0,520,485),Rect2(8,508,525,497),Rect2(580,487,386,531),Rect2(1100,487,341,537)]
func cut(i,x,y,w,h):
	draw_texture_rect_region(CAST,Rect2(x,y,w,h),CUTS[i])
