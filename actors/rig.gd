extends Node2D
# Local pixels. The body origin stays on the floor, independent of the costume.
const R=preload("res://data/rules.gd")
const INK="10152c"
const WHITE="fff7df"
const RED="ec3142"
const BLUE="39f6ee"
const Motion=preload("res://actors/jack_motion.gd")
const CAST=preload("res://art/cast.svg")
var baking=false
var village=""
var lower=false
var draw_back=0.
var variant=0
var portrait=false
var title_pose=false
var smile=false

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
var shot_age=1000
var flash=0
var mouth=0
var acting=""
var turn=0.
var mood=0
var bubble=0
var role=0
var previous_pose=[]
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
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR

func pose(k,c,m,elapsed,now,dir=1):
	kind=k
	alt=c
	mode=m
	t=int(elapsed)
	clock=int(now)
	face=dir
	# Retain idle/portrait commands until a visible pose changes.
	var frame_key=clock/100 if m==0 and walk<0 and air==0 and shot_age>=220 else clock
	if portrait:frame_key=int((clock+variant*620)%3300<95)
	if not m and walk>=0 and not air and gun<0 and not turn and not acting and clock%3300>95:frame_key=walk/(55 if k==0 else 80)
	var key=[frame_key,air,turn,walk>=0,k,c,m,dir,phase,flash,gun,mouth,acting,mood,portrait,title_pose,variant,village,lower]
	if previous_pose==key:return
	previous_pose=key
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

# Local drawing units. 1 layer cell is 64 units with 4 texels per unit.
func piece(id,at,angle=0.,s=1.,tint=Color.WHITE):
	draw_set_transform(at.snapped(Vector2(.5,.5)),angle,Vector2.ONE*s)
	draw_texture_rect_region(CAST,Rect2(-32,-32,64,64),Rect2(id%6*256,id/6*256,256,256),tint)
	draw_set_transform(Vector2.ZERO)

func band(a,b,w,c):
	draw_line(a,b,Color(c),w,true)
	draw_circle(a,w*.5,Color(c),true,-1,true)
	draw_circle(b,w*.5,Color(c),true,-1,true)

func bend_limb(a,b,c,w,base,hi):
	for j in 2:
		var width=w+(1.9 if not j else 0.)
		band(a,b,width,INK if not j else base)
		band(b,c,width-1,INK if not j else base)
	band(a+Vector2(0,-1),b+Vector2(0,-1),w*.4,hi)

func leg(i,root,foot):
	var knee=root.lerp(foot,.52)+Vector2(3 if i else -2,-1)
	var dark=cloth if kind<4 else "262436"
	var hi=trim if kind<4 else "49546b"
	if kind==0:
		dark="562039" if alt else "1e2450"
		hi="a73b55" if alt else "424682"
	bend_limb(root,knee,foot,9 if kind in [0,5] else 7,dark,hi)
	if kind==0:
		for x in [-3,0,2]:
			band(foot+Vector2(x,-1),foot+Vector2(x-1,1),1.6,dark)
	piece(12 if not kind else 11,foot,-1.45 if not kind and mode in [3,5] and foot.x>20 else 0,.94 if kind!=5 else 1.12)

func arm(i,root,p):
	var raised=mode in [1,2,4,6,7,8,10,11,12,14,15,82] and phase==1
	var elbow=root.lerp(p,.5)+Vector2(-3 if not i else 2,1 if raised or gun==2 else 3)
	bend_limb(root,elbow,p,7 if kind in [0,5] else 5.2,"e68b4f" if not kind else cloth,"ffe097" if not kind else trim)
	if kind in [2,5]:piece(13,root,0,.78 if kind==2 else .95)
	if gun>=2:
		return
	if not i and kind==5 and mode in [0,82,83]:
		if village=="C":
			var c=Vector2(21 if not lower else 9,-14 if not lower else -6)
			for layer in [[12,INK],[11,"edbb6c"],[9.5,"7a3921"],[8,"b0592e"]]:draw_circle(c,layer[0],Color(layer[1]))
			for j in [-5,0,5]:band(c+Vector2(j,-6),c+Vector2(j,6),1,"733825")
			draw_circle(c,3.4,Color("e8d896"))
		else:piece(14,Vector2(18 if mode!=82 else 25,-13),-.07,.94)
	else:
		piece(9 if not kind else 10,p,0,1.1 if title_pose else 1.)

func head(p):
	if kind==0:
		var lag=sin((clock-65)*.012)*.19
		if mode in [1,2,3,4,5,6]:lag-=.48*sin(PI*clampf(t/float(R.ms(mode)),0,1))
		if mode==188:lag-=.42*smoothstep(70.,900.,t)
		if mode in [201,202]:lag+=sin(t*.033)*.41
		lag+=turn*.66
		if mode==44 and t>750:lag=-.42
		if not portrait:piece(2,p+Vector2(-10,-2),lag-(.23 if walk<0 else 0),1.,Color("b9739c") if alt else Color.WHITE)
	piece(0,p,0,1.,Color("f4c093") if kind==1 else Color.WHITE)
	var blink=(clock+variant*620)%3300<95 or mode in [26,52,53,64,74] or mood==3
	for dx in [1,7]:
		var pos=p+Vector2(dx,4)
		if village!="" and mode in [64,74]:
			band(pos+Vector2(-2,0),pos+Vector2(0,-2),1.6,INK)
			band(pos+Vector2(0,-2),pos+Vector2(2,0),1.6,INK)
		elif village!="" and not blink:
			r(pos.x-2,pos.y-4,5,9,"fff9e1")
			r(pos.x,pos.y-4,2,8,"191626")
		elif blink and (kind<4 or village!=""):
			band(pos-Vector2(1.6,.1),pos+Vector2(1.6,-.4),1.65,INK)
		else:
			draw_rect(Rect2(pos-Vector2(2.7,4),Vector2(5.4,8)),Color("fffdf9"))
			draw_rect(Rect2(pos-Vector2(1.8,4.6),Vector2(3.6,9.2)),Color("fffdf9"))
			draw_rect(Rect2(pos-Vector2(.8,3.5),Vector2(2.4,7)),Color("18131a"))
			if mood>0:band(pos+Vector2(-1,5),pos+Vector2(1,5),.85,shade)
	if kind<=6:
		var lip=p+Vector2(4,10.6)
		if not kind and mode in [3,5] and phase==1:
			draw_circle(lip,3.6,Color(INK))
			draw_circle(lip+Vector2(-1,1),1.5,Color("ff697a"))
		elif mode==71:
			var u=smoothstep(65.,186.,t)-smoothstep(422.,558.,t)
			var tip=lip+Vector2(8*u,(4+sin(t*.038))*u)
			band(lip,tip,5,INK)
			band(lip,tip,3.3,"ff5a65")
		elif mode in [64,74]:
			var beat=abs(sin(t*.016))
			band(lip,lip+Vector2(0,beat*3),5,INK)
			band(lip-Vector2(2,1),lip+Vector2(2,-1),1.7,WHITE)
			band(lip+Vector2(-1,beat*3),lip+Vector2(1,beat*3),1.5,"f77169")
		elif mouth or mode in [35,53]:
			band(lip+Vector2(0,-.65),lip+Vector2(0,mouth*.55),3.7,INK)
			band(lip+Vector2(-.7,.8),lip+Vector2(.8,.8),1.1,"f77169")
		elif mood==3:
			band(lip-Vector2(2,0),lip+Vector2(2,0),3.6,INK)
			band(lip-Vector2(2,0),lip+Vector2(2,0),1.7,WHITE)
		elif title_pose or mode in [48,49,50,51,63,69]:
			band(lip+Vector2(-2,-.9),lip+Vector2(-.4,.3),1.24,INK)
			band(lip+Vector2(-.4,.3),lip+Vector2(2,-.3),1.24,INK)
		else:band(lip-Vector2(1.3,0),lip+Vector2(1.3,0),1.15,INK)
	if mood==2:band(p+Vector2(-2,6),p+Vector2(-2,9),1.8,BLUE)
	if village!="":
		var dye={"A":"8f4c27","B":"628638","C":"a86a33"}[village]
		for offset in [-1,0]:
			var pt=p+Vector2(0,-3)
			draw_arc(pt,12-offset,PI,TAU,18,Color(INK if offset else dye),5,true)
		band(p+Vector2(-12,-4),p+Vector2(13,-4),5,INK)
		band(p+Vector2(-12,-4),p+Vector2(13,-4),3,dye)
		for j in [-7,-2,3,8]:band(p+Vector2(j,-13+abs(j)*.4),p+Vector2(j,-7),2.5,dye)
		band(p+Vector2(-8,-11),p+Vector2(5,-12),2.4,"e1a650" if village!="B" else "acc752")
		if village=="B":
			band(p+Vector2(-12,-4),p+Vector2(-10,8),6,dye)
			band(p+Vector2(-10,11),p+Vector2(11,11),5,"b82729")
		if village=="C":band(p+Vector2(-1,-15),p+Vector2(-1,-4),3,"ffe398")
	else:piece([1,3,4,5,6+variant,8,15][kind],p)
	if kind==1:
		var lift=-6 if mode in [45,49] and t>350 and t<1200 else 0
		for x in [-4,4]:
			var q=p+Vector2(x,0+lift)
			tile(q.x,q.y,9,9,accent)
			r(q.x+1,q.y+1,7,6,"38627e")
			band(q+Vector2(2,4),q+Vector2(5,2),1.45,"81f9ff")
			band(q+Vector2(6,5),q+Vector2(6,3),1.6,WHITE)
		band(p+Vector2(-11,lift+2),p+Vector2(-4,lift+3),2.,INK)
		if lift:
			band(p+Vector2(6,-6),p+Vector2(12,-6),1,WHITE)
			band(p+Vector2(9,-9),p+Vector2(9,-3),1,WHITE)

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
		2,3,4,5:piece(14+id,Vector2(x,y))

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

const STRIKES=preload("res://art/strikes.png")
const JACK_STEPS=preload("res://art/jackSteps.png")
const MARCH=preload("res://art/march.png")
func _draw():
	if not baking and kind==0 and not alt and not portrait and not title_pose and acting=="" and not mood and not mouth and not flash and not mode and not air and gun<0 and not turn and clock%3300>=95:
		var col=(walk/55)%8 if walk>=0 else (clock/100)%12
		draw_texture_rect_region(JACK_STEPS,Rect2(-32,-58,72,62),Rect2(col*288,248 if walk>=0 else 0,288,248))
		return
	if not baking and not mouth and village!="" and not flash and (mode in [82,83] or lower):
		var col=11 if lower else (roundi(8*draw_back) if mode==83 else 9+(t/90)%2)
		draw_texture_rect_region(STRIKES,Rect2(-33,-61,86,68),Rect2(col*258,"ABC".find(village)*204,258,204))
		return
	if not baking and mouth==0 and village!="" and mode==0 and not lower and flash==0 and (clock+variant*620)%3300>=95:
		var col=4+(walk/80)%8 if walk>=0 else (clock/136)%4
		draw_texture_rect_region(MARCH,Rect2(-32,-58,72,62),Rect2(col*288,"ABC".find(village)*248,288,248))
		return
	palette()
	if portrait:
		head(Vector2.ZERO)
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
		0:
			a=Vector2(-6,-25);b=Vector2(15,-27);left.x=-10;right.x=10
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
		a=Vector2(23,-26)
		b=Vector2(21,-27)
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
			var pat=minf(absf(t-450.),absf(t-750.))
			var strike=1.-smoothstep(20.,133.,pat)
			a=Vector2(hip-21+strike*13,-21+strike*9)
			b=Vector2(14,-18-strike*5)
			lean-=strike*3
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
	var sh=Vector2(lean,-19+bob*.65+crouch*.65)
	var center=Vector2(hip,-10+crouch*.36)
	var top=sh+Vector2(1,-14.2)+h
	if mode in [34,36,37,38]:
		a=Vector2(24,-22)
		b=Vector2(20,-20)
	if kind==0:
		top.x+=1
		if walk>=0:top.x+=2
		if mode==26:top.x-=3
	if title_pose:
		top+=Vector2(1,-1)
		a=Vector2(-7,-24)
		b=Vector2(16,-29)
	if mode==35:
		top.y-=2
		a=Vector2(-17,-19+wave*4)
		b=Vector2(17,-16-wave*4)
	if mode==82:
		a=Vector2(29,-27)
		b=Vector2(10,-24)
	if mode==83:
		a=Vector2(-17,-22)
		b=Vector2(14,-22)
	if mode==191:
		lean=4
		a=Vector2(-12,-15)
		b=Vector2(13,-23)
		left.y+=4
	var delta=Vector2(0,5+bob*.6)
	if mode not in [34,36,37,38]:
		a+=delta
		b+=delta
	if mode==4 and phase==1:a.x+=7
	if mode==6 and phase==1:a.x+=6
	if mode==0 and walk<0 and air==0 and gun<0:
		if kind==0 and not title_pose:
			a=Vector2(-6,-20+bob*.7)
			b=Vector2(15,-22+bob*.7)
		elif kind==4:
			a=Vector2(-10,-13+bob*.55)
			b=Vector2(13,-15+bob*.45)
		elif kind==5:
			a=Vector2(9,-15+bob*.5)
			b=Vector2(15,-18)
	if kind==0:
		var joints=Motion.sample(self,[sh,center,top,a,b,left,right])
		sh=joints[0]
		center=joints[1]
		top=joints[2]
		a=joints[3]
		b=joints[4]
		left=joints[5]
		right=joints[6]
		Motion.streak(self)
	if acting!="":
		a=Vector2(-8,-11+wave*2)
		b=Vector2(12,-13)
		if acting=="pocket":
			top+=Vector2(3,4)
			a=Vector2(-3+wave*4,-10+wave*2)
			b=Vector2(8,-11-wave*2)
		elif mouth:b=Vector2(17,-20+wave*3)
	var recoil=clampf(1.-shot_age/(180. if gun==4 else 124.),0.,1.)
	if gun==2 and kind==0 and shot_age>=124 and shot_age<220:
		# The wrists settle just below the aiming line, then lift back to it.
		recoil=-.12*sin(PI*(shot_age-124)/96.)
	var aim=sin(clock*.007)*.023
	if walk>=0:aim+=sin(walk*.025)*.075
	if air:aim=-.18 if air==1 else .15
	aim=aim*clampf((shot_age-65.)/140.,0.,1.)-recoil*.115
	var mount=Vector2(4.-recoil*2.8,-19.5+bob*.38-recoil*.65)
	if gun==2:
		aim-=recoil*.53
		mount+=Vector2(12.-3.*recoil,-3.-4.*recoil)
		if not air and walk<0:
			left.x=-13
			right.x=12
			top.x-=recoil*3
	elif gun==4:
		aim-=recoil*.12
		mount.x-=recoil*3
	if gun>=2:
		a=mount+Vector2(6 if gun==2 else -3,6).rotated(aim)
		b=mount+Vector2(17 if gun!=2 else 3,5).rotated(aim)

	if kind==3:
		var pack=sh+Vector2(-16,-4)
		tile(pack.x-3,pack.y,15,15,"4a465b")
		tile(pack.x-3,pack.y+2,14,8,"d36a2d")
		r(pack.x-1,pack.y+3,9,2,"ffb550")
		for j in [-2,5]:
			var nozzle=pack+Vector2(j,12)
			tile(nozzle.x,nozzle.y,6,6,"838ca3")
			r(nozzle.x+1,nozzle.y+4,4,1,"ffab36")
			if mode==191:
				band(nozzle+Vector2(3,6),nozzle+Vector2(3,15+now%4),4.5,"ff6627")
				band(nozzle+Vector2(3,6),nozzle+Vector2(3,12+now%3),2.2,"fff29c")
			elif mode==47 and t>900 and t<1250:
				r(nozzle.x,nozzle.y+6+(t-900)/50,4,3,WHITE)
	if kind==1:
		tile(sh.x-16,sh.y-5,9,15,"29467b")
		r(sh.x-14,sh.y-3,5,10,BLUE)
		for j in [0,4]:r(sh.x-14,sh.y+j,5,1,INK)
	leg(1,center+Vector2(3,0),right)
	leg(0,center-Vector2(3,0),left)
	arm(1,sh+Vector2(6,1),b)
	var jacket=cloth if kind!=0 else "d56520"
	var hi=trim if kind!=0 else "ffb837"
	if kind==4:
		jacket={"A":"272534","B":"234d42"}.get(village,"383653")
		hi="586281"
	if kind==5:
		jacket="343750"
		hi="77819f"
	draw_line(center,sh,Color(INK),15 if kind!=5 else 20)
	draw_line(center,sh,Color(jacket),13 if kind!=5 else 18)
	band(sh-Vector2(5,0),sh+Vector2(6,0),8,hi)
	band(sh+Vector2(-6,1),sh+Vector2(5,1),2.2,accent if kind<4 else "dfaf60")
	band(center-Vector2(7,0),center+Vector2(7,0),5,INK)
	var belt="d52835" if kind==0 and not alt else ("521b39" if kind==0 else "614039")
	band(center-Vector2(7,0),center+Vector2(7,0),3.1,belt)
	if not kind:
		band(center-Vector2(5,0),center-Vector2(8,-5),3.6,INK)
		band(center-Vector2(5,0),center-Vector2(8,-5),2.2,belt)
		band(center-Vector2(5,0),center-Vector2(11,-2),2.2,belt)
		band(center-Vector2(5,.5),center-Vector2(4,.5),2.2,"ff6841")
	else:tile(center.x,center.y-2,6,5,"ffcf74")
	if village=="B" and mode in [0,82,83]:
		var fork=Vector2(17,-23)
		for d in [-1,1]:
			var end=fork+Vector2(3,d*6)
			band(fork,end,3.8,"683417")
			band(end,Vector2(16-16*draw_back,-23),1.4,INK)
		band(fork,fork+Vector2(0,9),3,"b06829")
		a=Vector2(16-16*draw_back,-23)
	elif kind==4 and mode in [0,82,83]:
		var tip=b+Vector2(8,-17).rotated(-draw_back*1.6) if mode!=82 else a+Vector2(12,-3)
		band(b,tip,4.6,INK)
		band(b,tip,2.5,"9b583c")
		band(tip,tip+Vector2(0,.5),2.7,"ffc876")
	head(top)
	arm(0,sh-Vector2(6,-1),a)
	if kind==2 and gun<0 and mode not in [34,35,36,37,38]:
		if mode in [10,11,12,13,190]:prop(6,a.x,a.y)
		else:
			band(Vector2(11,-5),Vector2(18,-32),3.9,INK)
			band(Vector2(11,-5),Vector2(18,-32),2,"cf8851")
			tile(15,-36,12,13,"7388a9")
			r(24,-37,3,15,"cdfaff")
			r(17,-33,4,4,WHITE)
	if gun>=2:
		piece(21 if kind==0 else 10,b,aim,.94 if kind==0 else .82)
		piece(14+gun,mount,aim)
		piece(22 if kind==0 else 10,a,aim,.94 if kind==0 else .83)
		if shot_age<65:
			var nozzle=mount+Vector2([0,0,20,28,25,25][gun],0).rotated(aim)
			piece(20,nozzle,aim,1.-shot_age*.005)

	elif gun>=0:prop(gun,a.x,a.y)
	if item>=0:prop(item,b.x,b.y)
	if mode==55:thought(5,-70)
	if mode==62 and t>=850 and t<965:
		r(17,-49,3,26,WHITE);r(5,-38,28,3,WHITE)
	if mode==188 and t>=1200:
		var u=1.-minf(1.,(t-1200.)/190.)
		draw_arc(a,7+3*u,0,TAU,20,Color(.65,1.,1.,.45+.55*u),1.6)
		if u>0:
			band(a-Vector2(0,11)*u,a+Vector2(0,11)*u,2,WHITE)
			band(a-Vector2(11,0)*u,a+Vector2(11,0)*u,2,WHITE)
	if mode in [188,190,6]:
		for j in 6:
			var p=a+Vector2.from_angle(j*TAU/6+now*.63)*(7+(now+j)%4)
			r(p.x,p.y,3,3,WHITE if j%2 else BLUE)
	if mode==201:
		for j in 9:
			var u=fposmod(t*.005+j*.33,1.)
			var xx=(1 if j%2 else -1)*(8+u*22)
			r(xx,-9-18*sin(u*PI),3,3,"bdffff")
		for k in 12:r(-23+k*4,-10+sin(t*.028+k)*2,5,4,"74dcec")
	if flash>0:
		for j in 7:
			var d=Vector2.from_angle(j*TAU/7+clock*.004)
			band(sh+d*6,sh+d*(16+j%3*2),1.65,"fff1a6")
		draw_circle(sh,6,Color("fffbdbd0"),true,-1,true)

