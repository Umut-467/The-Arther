extends RefCounted
const SHEET=preload("res://art/guard.png")
const ORIGIN=Vector2(41,119)
const HEAD=Vector2(46,20)
var r
var guard_material=ShaderMaterial.new()
const SOURCE=preload("res://art/Jack_original.webp")
const GUARD=preload("res://actors/guard.gdshader")
var row
var ratio
var center

func part(i,v=Vector2.ZERO,pivot=Vector2.ZERO,angle=0.,stretch=Vector2.ONE):
	var scale=stretch*ratio
	r.draw_set_transform(((pivot+v-center)*ratio).snapped(Vector2(.5,.5)),angle,scale)
	r.draw_texture_rect_region(SHEET,Rect2(-pivot,Vector2(88,128)),Rect2(i*88,row*128,88,128))

func local():
	r.draw_set_transform(-center*ratio,0,Vector2.ONE*ratio)

func face(v):
	part(5,v)
	local()
	var x=v.x
	var y=v.y
	if r.mood==3 or r.mode==26:
		r.r(x+41,y+20,6,4,"da874e")
		r.r(x+42,y+21,5,2,r.INK)
		r.tile(x+41,y+27,8,5,"fff9d7")
		r.r(x+45,y+28,1,3,"cbab86")
	elif r.mood>0:
		r.r(x+41,y+23,5,1,"993d29")
		r.r(x+40,y+24,3,1,"b55b47")
		if r.mood==2:
			r.r(x+39,y+24,2,4,"c9f9ff")
			r.r(x+42,y+29,3,2,r.INK)
	elif r.mode==48 or r.smile:
		r.r(x+41,y+28,2,2,r.INK)
		r.r(x+43,y+29,4,1,r.INK)
		r.r(x+43,y+28,3,1,"fff9cf")
	if r.mouth:
		r.r(x+42,y+28,6,2+r.mouth,r.INK)
		r.r(x+43,y+29,4,r.mouth,"f9825b")

func fist(i,delta,base):
	var shoulder=Vector2(55,34) if i else Vector2(21,33)
	var wrist=Vector2(64,52) if i else Vector2(23,46)
	var a=shoulder+base
	var b=wrist+delta
	local()
	if delta.distance_to(base)>6:
		var elbow=(a+b)/2+Vector2(-4 if not i else 4,5)
		r.limb(a,elbow,10,"ae4a2e","f9b46d")
		r.limb(elbow,b,8,"c1603b","f5ae64")
	part(6+i,base)
	part(8+i,delta)
	r.bones[2+i].position=(b-ORIGIN)*ratio

func render(actor):
	r=actor
	r.material=null
	row=2 if r.title_pose else r.alt
	ratio=.5
	center=ORIGIN
	var m=r.mode
	var wave=sin(int(r.t/100)*.95)
	var b=int(round(sin(floor(r.clock*.006)*TAU/7.2)))
	if r.portrait:
		center=HEAD
		ratio=.92
		part(4)
		face(Vector2.ZERO)
		reset()
		return
	if m==0 and not r.portrait and not r.alt and r.gun<0 and r.walk<0 and r.air==0 and not r.mood:
		if not guard_material.shader:guard_material.shader=GUARD
		r.material=guard_material
		var breath=b*(.25 if r.title_pose else .5)
		r.draw_texture_rect(SOURCE,Rect2(-20.5,-60+breath,1060./24.,64-breath),false)
		reset()
		return
	var a=Vector2(0,b)
	var f=a
	var sh=a
	var hip=Vector2.ZERO
	var rear=Vector2.ZERO
	var lead=Vector2.ZERO
	var side=0.
	var front=0.
	if r.title_pose:
		a=Vector2(3,-3+b)
		f=Vector2(1,-6+b)
		sh=Vector2(1,b)
	if r.walk>=0:
		var i=int(r.walk/80)%5
		var z=[1.,.41,-.79,-.98,0.][i]
		side=-.45*z-.17
		front=.28-.49*-z
		rear=Vector2(0,-[0,9,12,0,0][i])
		lead=Vector2(0,-[7,0,0,4,11][i])
		sh=Vector2(4,[0,-3,0,-2,-3][i])
		a=sh+Vector2(z*10,0)
		f=sh-Vector2(z*8,4)
	if r.air:
		side=.52
		front=-.45
		rear=Vector2(-1,-4 if r.air==1 else -10)
		lead=Vector2(3,-9 if r.air==1 else -2)
		f.y=-9
		a.x=-3
	if m in [1,2,3,4,5,6]:
		var power=[-.22,1.,.25][r.phase]
		sh=Vector2(7*power,0)
		match m:
			1:f=Vector2(41,-12)*power
			2,6:a=Vector2(81 if m==6 else 76,-8)*power
			3,5:
				front=-1.03*power
				lead=Vector2(8,-9)*power
				sh.x=-6*power
				a.y=-8
			4:a=Vector2(55,-36)*power
	elif m==188:
		sh=Vector2(-4,5)
		a=Vector2(-6,7)
		f=Vector2(2,-10)
	elif m in [26,27,183,185,25]:
		var amount=1. if m in [27,185] else (.6 if m==183 else .22)
		sh=Vector2(-12,29)*amount
		hip=Vector2(0,17)*amount
		side=.32*amount
		front=-.3*amount
		f=sh+Vector2(8,7)
		a=sh+Vector2(-4,6)
		if m==26:
			sh.x=-[2,10,1][mini(2,r.t/60)]
			sh.y=3
			a=sh
	elif m in [34,36,37,38]:
		sh.x=3 if m!=37 else -6
		f=Vector2(20,-13)
		a=Vector2(71,20)
	elif m==44:
		a=Vector2(18,-2+wave*2)
		f=Vector2(-13,-3)
		if r.t>800:sh.y+=2
	elif m==48:
		a=Vector2(-3,-45+wave*3)
	elif m==172:f=Vector2(8+wave*9,-13)
	if r.gun>=0:
		a=Vector2(30,-4)
		f=Vector2(12,-6)
	r.bones[0].position=(Vector2(34,66)+hip-center)*ratio
	r.bones[1].position=(Vector2(21,33)+sh-center)*ratio
	r.bones[6].position=(Vector2(38,32)+sh-center)*ratio
	r.bones[7].position=(HEAD+sh-center)*ratio
	r.bones[4].position=(Vector2(22,117)+rear-center)*ratio
	r.bones[5].position=(Vector2(67,117)+lead-center)*ratio
	# Keep the supporting foot on the baseline throughout the run.
	if r.walk>=0 and not r.air:
		for j in 2:
			var off=Vector2(-9,52) if j==0 else Vector2(23,52)
			var offset=off.rotated(side if j==0 else front)-off
			if j==0:rear.y-=round(offset.y)
			else:lead.y-=round(offset.y)
	part(1,lead,Vector2(44,66),front)
	part(0,rear,Vector2(31,66),side)
	fist(1,f,sh)
	part(2,sh,Vector2(32,65),0,Vector2(1,1+(hip.y-sh.y)/39))
	part(3,hip)
	var lag=int(sin(floor((r.clock-65)*.009)*.82)*2)
	part(4,sh,Vector2(35,18),lag*.06+(.23 if m==44 and r.t>800 else 0.))
	face(sh)
	fist(0,a,sh)
	r.draw_set_transform(Vector2.ZERO)
	if r.gun>=0:r.prop(r.gun,10,-32)
	if m in [188,6]:
		var q=(Vector2(23,46)+a-center)*ratio
		for j in 8:
			var u=q+Vector2.from_angle(j*TAU/8+floor(r.clock/60.)*.5)*(8+(j%3))
			r.r(u.x,u.y,2,2,r.BLUE if j%2 else r.WHITE)
	reset()

func reset():
	r.draw_set_transform(Vector2.ZERO)
	r=null

