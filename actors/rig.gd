extends Skeleton2D
# Local pixels. The body origin stays on the floor, independent of the costume.
const R=preload("res://data/rules.gd")
const INK="10152c"
const WHITE="fff7df"
const RED="ec3142"
const BLUE="39f6ee"
var watch=preload("res://actors/watch.gd").new()
var variant=0
var portrait=false
var title_pose=false
var smile=false
var boxer=preload("res://actors/boxer.gd").new()
var kind=0
var alt=0
var mode=0
var t=0
var clock=0
var face=1
var phase=0
var walk=-1
var air=0
var gun=-1
var flash=0
var mouth=0
var mood=0
var bubble=0
var role=0
var bones=[]
var lean=0
var hip=0
var skin="f69a56"
var light="ffcf86"
var shade="c05942"
var cloth="374784"
var trim="617cbd"
var accent=RED
var joint=Vector2.ZERO

func _ready():
	for label in ["Hip","Shoulder","Hand","FarHand","Boot","FarBoot","Collar","Face"]:
		var b=Bone2D.new()
		b.name=label
		b.set_autocalculate_length_and_angle(false)
		b.length=5
		b.rest=Transform2D.IDENTITY
		add_child(b)
		bones.append(b)

func pose(k,c,m,elapsed,now,dir=1):
	kind=k
	alt=c
	mode=m
	t=int(elapsed)
	clock=int(now)
	face=dir
	queue_redraw()

func r(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),w,h),Color(c))

func tile(x,y,w,h,c):
	r(x+1,y,w-2,h,INK)
	r(x,y+1,w,h-2,INK)
	r(x+1,y+1,w-2,h-2,c)

func line(a,b,width,c):
	var n=maxi(1,int((a-b).abs().max_axis_index()==1)*int(abs(a.y-b.y)))
	n=maxi(n,int(abs(a.x-b.x)))
	for i in n+1:
		var p=a.lerp(b,float(i)/n)
		r(p.x-floor(width/2.0),p.y-floor(width/2.0),width,width,c)

func limb(a,b,width,c,highlight):
	line(a,b,width+2,INK)
	line(a,b,width,c)
	line(a-Vector2(1,1),b-Vector2(1,1),maxi(width-3,1),highlight)

func palette():
	skin=["f59551","bd6d45","ef975f","d28151","e98a4e","b45b44","df8956"][kind]
	light=["ffd084","f7b76c","ffd29c","ffbe76","ffbd77","ed8e5b","ffbe85"][kind]
	shade="a33c3e"
	cloth=(["833047","466a58","603d81","f0d9a9"] if alt else ["303d77","2365a6","386183","914530","595689","484972","387275"])[kind]
	trim=(["bd4861","7d9b56","b76ccc","fff7d6"] if alt else ["5463ad","59b9e7","6fa9b3","e98031","a182aa","7a80ae","64b6a5"])[kind]
	accent=(["962440","ef9950","9a6ade","ff853c"] if alt else [RED,BLUE,"efeac7","ffbc40","f4524a","ff9339","fbcd73"])[kind]

func leg(i,a,foot,knee):
	var boot=kind!=0
	limb(a,knee,8,cloth,trim)
	limb(knee,foot,6,cloth,trim)
	r(knee.x-3,knee.y,6,2,"272346")
	r(foot.x-4,foot.y-2,8,2,accent if boot else "222345")
	tile(foot.x-4,foot.y,11,5,"343154" if boot else skin)
	r(foot.x-2,foot.y+1,6,1,trim if boot else light)
	if boot:r(foot.x-3,foot.y+3,9,1,accent)
	else:r(foot.x+4,foot.y+2,1,2,shade)
	bones[4+i].position=foot

func arm(i,a,b,bend):
	var elbow=(a+b)*0.5+bend
	var bare=kind in [0,4]
	limb(a,elbow,6,skin if bare else cloth,light if bare else trim)
	limb(elbow,b,5,shade if bare else cloth,skin if bare else trim)
	var wrap=b.lerp(elbow,0.37)
	tile(wrap.x-4,wrap.y-3,8,7,"c0d8e6" if kind==0 else "302947")
	r(wrap.x-3,wrap.y-2,6,2,WHITE if kind==0 else accent)
	var powered=(kind==0 and i==0)
	tile(b.x-4,b.y-4,9,9,"197fa5" if powered else skin)
	r(b.x-3,b.y-3,7,3,BLUE if powered else light)
	r(b.x-3,b.y,2,3,"e0ffff" if powered else shade)
	r(b.x+2,b.y-2,1,2,WHITE if powered else skin)
	if powered:
		r(b.x-1,b.y-2,3,5,WHITE)
		r(b.x-2,b.y-1,5,3,BLUE)
	bones[2+i].position=b

func head(x,y):
	# All heads share the same face anchor.
	draw_set_transform(Vector2(x,y))
	var hair=["ffba24","28233d","ca3839","652840","38355c","282441","44243b"][kind]
	var hi=["fff481","6478a8","ff7940","be5832","aca8cf","8280a8","ca7652"][kind]
	tile(-8,-8,17,17,skin)
	r(-4,-6,12,10,light)
	r(-6,-3,2,9,shade)
	r(-6,5,5,2,skin)
	r(0,7,7,1,skin)
	r(7,1,3,3,INK)
	r(7,1,2,2,light)
	if kind==0:
		var swing=int(sin((clock-65)*.011)*2)
		if mode==26 and t>50:swing=-4
		for i in (0 if portrait else 23):
			var v=int(sin((clock-65)*.012+i*.33)*1.4)
			var off=int(i*.32)+v+swing
			if mode==44 and t>750:off=4+int(3*sin(i*.2))
			r(-7-i,-5+off,2,4,"8f213a")
			r(-7-i,-5+off,2,2,RED)
			if i<16:r(-7-i,-5-off/2,1,2,"ff4442")
		if mode==44 and t>750:line(Vector2(-8,-3),Vector2(8,3+swing),2,RED)
	if kind==2 or kind==3:
		tile(-14,-14 if kind==2 else -6,10,11,hair)
		r(-12,-13 if kind==2 else -4,5,2,hi)
		r(-10,-8,3,13,hair)
		if kind==3:r(-12,-2,4,12,hair)
	if kind<4:
		tile(-9,-10,18,9,hair)
		r(-8,-5,4,6,hair)
		r(-7,-9,12,2,hi)
		r(-4,-11,9,2,hair)
		if kind in [0,1]:
			for i in 13:
				var yy=-11+i/2
				r(-10+i,-9-i/4,5,5,hair)
				r(i,yy,5,3,INK)
				r(i,yy,4,2,hi)
			r(-6,-12,11,2,hi)
			r(-7,-9,7,2,hair)
			r(4,-8,6,2,hair)
		if kind==0:
			r(-9,-6,18,3,RED)
			r(-8,-6,13,1,"ff6940")
			r(-9,-3,6,1,"a7223e")
			r(5,-6,4,1,hi)
		if kind==2:
			r(-8,-6,4,8,hair)
			r(-6,-5,6,3,hair)
			r(-2,-7,5,3,hair)
	else:
		tile(-9,-10,18,9,cloth)
		r(-8,-9,13,2,trim)
		r(-7,-6,17,3,accent)
		r(-8,-3,3,6,cloth)
		if kind==5:
			tile(-10,-2,6,8,"565779")
			r(-9,-1,3,4,accent)
	tile(-9,0,5,5,skin)
	var blink=clock%3300<100 or mode in [52,53,64,74] or mood==3
	for j in [-2,5]:
		if blink:
			r(j,-1,4,1,INK)
			r(j+1,-2,2,1,INK)
		else:
			r(j,-1,3,4,WHITE)
			r(j+1,-1,2,4,INK)
			r(j-1,-3 if mood!=2 else -2,4,1,INK)
			r(j+2,-2,2,1,INK)
			if mood>0:r(j,3,3,1,shade)
	if kind in [1,3]:
		var dy=-6 if kind==3 or mode in [45,47] and t>350 else 0
		for j in [-5,4]:
			tile(j,-3+dy,7,7,accent if kind==1 else "22849d")
			r(j+1,-2+dy,4,2,"95fffb")
			r(j+2,-2+dy,1,3,WHITE)
			if mode==45 and t>540:r(j+3,dy,2,3,"fbd545")
		r(2,-1+dy,3,1,INK)
		if mode in [45,49] and t>300:
			r(5,-3,8,1,WHITE)
			r(9,-7,1,9,WHITE)
	if kind in [4,5]:
		tile(-6,3,15,6,"26253e")
		r(2,4,5,1,accent)
	if mode==71:
		r(3,5,6,4,RED)
	elif mouth or mode in [53,64,74]:
		r(1,4,6,2+mouth,INK)
		r(2,5,4,1+mouth,"f15649")
	elif mood==3:
		tile(0,4,8,4,WHITE)
	elif kind<4 or kind==6:
		r(2,5,5,1,INK)
		if mode in [48,49,50,51] or mood==0:r(1,4,1,1,INK)
	if mood==2:r(-5,0,2,4,BLUE)
	if kind==6:
		r(-4,4,12,2,"512737")
		r(7,5,3,2,"512737")
	draw_set_transform(Vector2.ZERO)

func prop(id,x,y):
	draw_set_transform(Vector2(x,y))
	match id:
		0:
			for a in 4:
				draw_set_transform(Vector2(x,y),a*PI/2+int(clock/65)*.48)
				r(-1,-7,3,7,"ccf2fa")
				r(1,-3,2,4,"7d95b3")
		1:
			r(0,-1,16,3,WHITE)
			r(0,1,12,2,"8faacf")
			r(-2,-3,3,7,"de7c3c")
		2,3,4,5:
			var length=[0,0,15,23,28,24][id]
			tile(-3,-5,length,9 if id==4 else 7,"475777")
			r(-1,-4,length-4,2,"adbdda")
			r(0,1,4,5,"392e46")
			r(length-6,-5,5,6,accent)
			r(length-3,-3,6,4,INK)
			if id==4:tile(-9,-7,9,12,"838852")
			if id==5:r(2,-3,15,2,BLUE)
		6:
			limb(Vector2(-4,8),Vector2(5,-17),2,"874556","eaaa57")
			tile(2,-21,13,11,"93addb")
			r(12,-23,4,15,"d3ffff")
			r(6,-18,3,5,"416383")
		7:
			tile(-5,-6,11,14,"384174")
			r(-4,-5,9,9,BLUE)
		8:
			tile(-7,-5,16,11,"383456")
			tile(1,-3,7,7,BLUE)
			r(-3,-6,4,2,WHITE)
	draw_set_transform(Vector2.ZERO)

func thought(x,y):
	var k=clampf(minf(t,2300-t)/150.0,0,1)
	draw_set_transform(Vector2(x,y),0,Vector2(k,k))
	r(-8,13,3,3,WHITE)
	tile(-16,-10,32,22,WHITE)
	match bubble:
		0:
			r(-9,0,18,4,cloth);r(-10,-5,2,11,INK);r(-7,-3,6,3,accent)
		1:
			r(-7,-2,14,5,"d26a35");r(-4,3,8,2,cloth);r(0,-7,1,4,INK)
		2:
			r(-8,4,16,2,"e59336");r(-1,-4,2,9,shade);r(-6,-5,12,3,"2aa274")
		3:
			tile(-5,-3,11,10,RED);r(0,-6,4,3,"4ca541")
		4:
			tile(-5,-6,10,13,"ffc534");r(-1,-4,2,9,WHITE)
		5:
			r(-2,1,5,6,"c58544");tile(-5,-6,11,8,"fa8ab1")
		6:
			tile(-8,-4,16,9,"36c86a");r(8,-1,2,4,INK)
		7:
			tile(-9,-4,18,10,cloth);r(-6,0,5,1,WHITE);r(-4,-2,1,5,WHITE);r(5,-1,2,2,RED)
		8:
			tile(-6,-6,13,13,skin);r(-6,-5,14,3,cloth);r(-4,2,10,2,INK)
	draw_set_transform(Vector2.ZERO)

func _draw():
	if kind not in [4,5]:texture_filter=CanvasItem.TEXTURE_FILTER_PARENT_NODE
	if kind==0:
		boxer.render(self)
		return
	material=null
	palette()
	if portrait:
		head(0,0)
		return
	# Stepped local poses. Combat phase is derived by the controller, never by playback.
	var now=int(clock/100)
	var wave=sin(int(t/100)*.94)
	var bob=int(sin(int(clock/166.67)*TAU/7.2)*1.5)
	lean=0
	hip=0
	var a=Vector2(4,-30)
	var b=Vector2(16,-34)
	var left=Vector2(-9,-5)
	var right=Vector2(9,-5)
	var f=Vector2.ZERO
	var h=Vector2.ZERO
	var crouch=0
	# Distinct neutral silhouettes are independent of the shared hitboxes.
	match kind:
		1:
			left.x=-6;right.x=6;a=Vector2(-10,-19);b=Vector2(10,-25)
			lean=-1
		2:
			left.x=-12;right.x=12; a=Vector2(0,-24);b=Vector2(12,-25)
			bob+=2
		3:
			lean=4;left.x=-11;right.x=6;a=Vector2(-6,-22);b=Vector2(14,-29)
		4:
			left.x=-6;right.x=7;a=Vector2(0,-23);b=Vector2(11,-31)
		5:
			left.x=-13;right.x=13;a=Vector2(-9,-24);b=Vector2(16,-23)

	var item=-1
	if walk>=0:
		var stride=sin(floor(walk/80.0)*TAU/5.0+1.1)
		left=Vector2(stride*12,-5-maxf(0,stride)*6)
		right=Vector2(-stride*12,-5-maxf(0,-stride)*6)
		lean=2
		bob=-int(abs(stride)*3)
		a.x+=stride*5
		b.x-=stride*5
	if air!=0:
		right.y-=9 if air==1 else 4
		left.y-=3 if air==1 else 9
		left.x-=3
		bob=-1
	if mode in [1,2,3,4,5,6,7,8,10,11,12,13,14,15,82]:
		var amt=[-.33,1.0,.25][phase]
		lean=int(amt*5)
		if mode in [3,5]:
			right+=Vector2(22,-19)*amt
			lean=-3
			a=Vector2(-2,-34)
		elif mode in [1,8,10,14]: b+=Vector2(17,2)*amt
		elif mode==13:
			a=Vector2(22*cos(wave*3),-30+wave*7)
			b=a+Vector2(5,-5)
			if phase==1:
				for j in range(6):
					r(-30+j*3,-26+(j%3)*3,49,1,"96f8ed")
		elif mode==4:a+=Vector2(18,-17)*amt
		else:a+=Vector2(28,-1)*amt
	elif mode in [188,190]:
		a=Vector2(-10,-25)
		b=Vector2(15,-31)
		crouch=3
	elif mode==26:
		lean=[-2,-6,0][mini(t/60,2)]
		crouch=3 if t>=60 and t<120 else 0
	elif mode in [27,42,185,183]:
		crouch=14
		lean=-8
		a=Vector2(3,-7)
		b=Vector2(14,-10)
		if mode==183 or mode==27 and t>280:
			crouch=7
			lean=6
	elif mode==25:crouch=4
	elif mode in [34,36,37,38]:
		a=Vector2(18,-34)
		b=Vector2(21,-37)
		if mode==34:a.x-=5
		lean=-5 if mode==37 else 3
	elif mode==35:
		var q=(t/100)%4
		left+=Vector2([-4,5,3,-5][q],[-4,0,-8,-2][q])
		right+=Vector2([5,-3,-4,5][q],[-7,-2,-1,-5][q])
		a=Vector2(-14,-28+wave*8)
		b=Vector2(14,-35-wave*9)
		bob=0
	elif mode==44:
		a=Vector2(7,-29+wave*2)
		b=Vector2(11,-28)
		if t>750:h.y=2
	elif mode in [45,46,47,49,51,54,66]:
		a=Vector2(7,-43) if mode!=54 else Vector2(-6+wave*3,-52)
		if mode in [47,51,66]:a.y=-49
		if mode==46:
			a=Vector2(-8,-52) if t<700 else Vector2(-10,-33+wave*3)
			if t>700:r(-17,-39+(t/40)%21,3,3,WHITE)
	elif mode==48:a=Vector2(4,-58+wave*2)
	elif mode==50:h.y=-2
	elif mode==52:
		h.y=3+wave*2
		a=Vector2(-11,-18)
		b=Vector2(11,-17)
		r(12,-54+wave*3,4,4,"c4f2ff")
	elif mode==53:
		a=Vector2(6,-36)
		b=Vector2(-10,-48+wave*4)
	elif mode in [56,62,69]:
		a=Vector2(12,-34+wave*2)
		b=Vector2(18,-35)
		h.y=2
		item=7 if mode==56 else 8
	elif mode==57:
		r(12,-42+wave,6,1,WHITE)
		r(17,-47+wave,1,6,WHITE)
		h.y=-2
	elif mode in [58,60]:
		right+=Vector2(9 if mode==58 else 0,-abs(wave)*6)
		if mode==58:r(15+maxi(0,t-250)*.07,-4-abs(wave)*6,4,3,"968896")
	elif mode==59:
		a=Vector2(-15,-33+wave*4)
		b=Vector2(16,-33+wave*4)
	elif mode==61:
		bob=-8
		a=Vector2(-14,-45);b=Vector2(16,-47)
	elif mode in [63,65,67,68,70,76]:
		a=Vector2(14,-42+wave*6)
		if mode==63:
			a=Vector2(-15,-45);b=Vector2(15,-46)
			r(12,-55,2,6,skin);r(17,-55,2,6,skin)
		if mode==65:a=Vector2(22,-42+wave*9+role*9)
		if mode==67:a=Vector2(-16,-37+sin((t-role*180)*.01)*12)
		if mode==68:
			a=Vector2(21,-33) if role==0 else Vector2(-12,-22)
			h.x=-4*role
		if mode==70:r(a.x+3,a.y-6,3,6,skin)
		if mode==76:
			a=Vector2(11,-31);r(11,-41,3,8,skin)
	elif mode in [64,74]:
		a=Vector2(8,-28)
		b=Vector2(-6,-29)
		h.y=wave*3
		lean=-3
	elif mode in [72,73]:
		hip=wave*5
		lean=-4
		a=Vector2(hip-10,-18)
		if mode==72:
			a.x-=0 if abs(t-450)<80 or abs(t-750)<80 else 8
	elif mode==75:
		left.y-=maxf(0,wave)*9;right.y-=maxf(0,-wave)*9
		a=Vector2(-16,-38+wave*12);b=Vector2(15,-38-wave*12)
	elif mode==77:
		lean=4 if t<900 else 10
		a=Vector2(14,-26)
		b=Vector2(17,-24)
		if t>=900:crouch=7
		limb(Vector2(14,-26),Vector2(14+maxf(0,t-900)*.06,-2),3,"8d5237","ffac56")
	elif mode==78:
		a=Vector2(15,-27)
		tile(10,-39,18,25,"8d93c8")
		r(13,-30,12,2,accent)
		r(18,-30 if t<900 else -36,2,7,accent)
		h.y=3 if t<900 else -2
	elif mode==79:
		h.y=wave*4
		a=Vector2(16,-11-wave*5)
		r(2,-54+h.y,6,3,"fffaa1");r(18+wave*12,-3,11,2,"fffaa1")
		lean=6
	elif mode==80:
		a=Vector2(14,-35+wave*3)
		if t>1170:b=a+Vector2(4,1)
		draw_arc(a+Vector2(0,-7),6,0,TAU,12,Color(WHITE),2)
		r(a.x+wave*6,a.y-7,2,2,accent)
	elif mode==81:
		a=Vector2(20,-28)
		tile(11,-29,12,14,"444e69")
		for j in 3:r(12+j*4,-43+(now+j)%3,3,14,trim)
		for j in 4:r(9+j*4,-50+wave*2,4,1,WHITE)
		h.x=-3
	elif mode==172:a=Vector2(13+wave*5,-33)
	elif mode==83:
		crouch=4;lean=-3
		a=Vector2(-11,-45)
	if gun>=0:
		a=Vector2(9,-32)
		b=Vector2(16,-31)
		if phase==1:a.x-=3
	if kind==3:
		tile(-16,-35,10,21,trim)
		r(-15,-34,6,5,accent)
		for j in [-17,-11]:
			tile(j,-20,6,10,"3a3a57")
			r(j+1,-17,4,3,"cacfd4")
			r(j,-12,6,2,"ff8136")
		if mode==47 and t>900 and t<1250:
			r(-17,-10+(t-900)/50,4,3,WHITE)
		if mode==191:
			r(-15,-14,7,10+now%4,"fc653d")
			r(-14,-14,4,7,"fff499")
			r(-15,-2+now%4,4,3,"ffe784")
	if kind==1:
		tile(-16,-36,9,19,"29467b")
		r(-14,-33,5,11,BLUE)
		r(-14,-30,5,1,INK)
		r(-14,-26,5,1,INK)
	var v=bob+crouch
	var center=Vector2(hip,-19+crouch*.6)
	var sh=Vector2(lean,-32+v)
	a.y+=bob;b.y+=bob
	bones[0].position=center
	bones[1].position=sh
	bones[6].position=sh+Vector2(-5,-2)
	bones[7].position=sh+Vector2(2,-10)+h
	if kind in [4,5]:
		watch.draw_guard(self,center,sh,a,b,left,right,item)
		return
	leg(1,center+Vector2(3,0),right,right.lerp(center,.52)+Vector2(5,0))
	leg(0,center-Vector2(3,0),left,left.lerp(center,.52)+Vector2(-4,0))
	arm(1,sh+Vector2(5,2),b,Vector2(3,6))
	var jacket=cloth if kind!=0 else "262949"
	limb(center,sh,12,jacket,trim if kind!=0 else "41456b")
	var half=[9,7,10,8,6,13,10][kind]
	tile(sh.x-half,sh.y-3,half*2,10,jacket)
	r(sh.x-half+2,sh.y-2,half*2-4,2,trim if kind!=0 else "565a83")
	r(sh.x+3,sh.y+1,2,9,accent)
	r(sh.x+5,sh.y+2,3,3,WHITE)
	if kind==0:
		limb(sh+Vector2(-6,-1),center+Vector2(3,-1),2,"af243c","ef3a40")
	r(hip-8,center.y-2,17,4,accent)
	r(hip+3,center.y-2,4,3,"ffe19b")
	if kind==0:
		r(hip-11,center.y-1,5,6,RED);r(hip-14,center.y+3,6,3,RED)
	if kind==3:
		limb(sh+Vector2(-8,-5),sh+Vector2(4,2),3,"d38045","ffefbd")
	if kind in [2,5]:
		for side in [-1,1]:
			var x=sh.x+side*(12 if kind==5 else 9)
			tile(x-6,sh.y-4,12,10,"222841")
			r(x-5,sh.y-3,10,2,trim)
			r(x-4,sh.y+2,3,2,accent)
	head(bones[7].position.x,bones[7].position.y)
	arm(0,sh-Vector2(6,0),a,Vector2(-1,5))
	if kind==2 and gun<0 and mode not in [34,35,36,37,38]:
		if mode in [10,11,12,13,190]:prop(6,a.x,a.y)
		else:
			limb(Vector2(10,-7),Vector2(16,-39),2,"70372e","ffb665")
			tile(13,-43,12,13,"697aa5")
			r(23,-44,3,16,"dbffff")
			r(16,-40,4,4,"aee9f3")
	if kind==1 and mode not in [26,27,35]:
		tile(-13,-26,7,11,"223653")
		r(-12,-24,5,6,BLUE)
		r(-11,-23,2,5,WHITE)
	if gun>=0:prop(gun,a.x,a.y)
	if item>=0:prop(item,b.x,b.y)
	if mode==55:thought(5,-70)
	if mode==62 and t>=850 and t<965:
		r(17,-49,3,26,WHITE);r(5,-38,28,3,WHITE)
	if mode in [188,190,6]:
		for j in 6:
			var p=a+Vector2.from_angle(j*TAU/6+now*.63)*(7+(now+j)%4)
			r(p.x,p.y,3,3,WHITE if j%2 else BLUE)
	if flash>0:
		r(-9,-45,18,32,"ffffffaf")

