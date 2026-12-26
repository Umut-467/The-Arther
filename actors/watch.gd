extends RefCounted
# Uniform layer size and local pivots make the same pose work at both target scales.
const ATLAS=preload("res://art/watch.svg")
var r
var tank
const EDGE=Color("151020")

func layer(id,pos,angle=0.,s=1.,color=Color.WHITE):
	r.draw_set_transform(pos,angle,Vector2.ONE*s)
	r.draw_texture_rect_region(ATLAS,Rect2(-32,-32,64,64),Rect2(id%5*256,id/5*256,256,256),color)
	r.draw_set_transform(Vector2.ZERO)

func bar(a,b,w,color):
	r.draw_line(a,b,color,w,true)
	r.draw_circle(a,w/2.,color,true,-1,true)
	r.draw_circle(b,w/2.,color,true,-1,true)

func folded(a,b,c,width,dark,light):
	for j in 2:
		var w=width+1.9 if j==0 else width
		bar(a,b,w,EDGE if j==0 else dark)
		bar(b,c,w-.6,EDGE if j==0 else light)
	bar(a+Vector2(0,-1),b+Vector2(-1,-1),width*.29,light)

func arm(side,root,hand):
	var bend=Vector2(-2 if side==0 else 3,5)
	if r.mode==82:bend*=.32
	var elbow=(root+hand)*.5+bend
	folded(root,elbow,hand,7.8 if tank else 5.3,Color("282539"),Color("525573") if tank else Color("734335"))
	var cuff=elbow.lerp(hand,.58)
	bar(cuff,hand,9 if tank else 6.4,EDGE)
	bar(cuff,hand,7 if tank else 4.6,Color("ad7043") if tank else Color("392633"))
	layer(11 if tank else 10,hand,(hand-root).angle()*.24,1 if tank else .87)
	r.bones[2+side].position=hand

func draw_guard(actor,center,sh,a,b,left,right,item):
	r=actor
	tank=r.kind==5
	r.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var mode=r.mode
	var sec=r.clock*.001
	var breath=sin(sec*4.6+r.variant*1.7)
	var face=r.bones[7].position
	var tilt=(sh.x-center.x)*.022
	if mode==0:
		sh.y=-31.5+breath*.66
		face=sh+Vector2(1.5,-11.3)
		tilt=breath*.026
		a=Vector2(-4 if tank else -1,-22+breath)
		b=Vector2(17 if tank else 14,-26+breath*1.3)
		if r.variant==1:
			a=Vector2(-7,-19+breath)
			b=Vector2(12,-23-breath)
	elif mode==35:
		face.y-=1.5
		tilt=-.13
		a.x-=2
	elif mode==83:
		a=Vector2(-14,-28)
		b=Vector2(12,-24)
		tilt=-.16
	elif mode==82:
		a=Vector2(33,-30)
		b=Vector2(8,-24)
	elif mode==42:
		tilt=-.65
		face.x-=5
	r.bones[7].position=face
	r.bones[6].position=sh+Vector2(-5,2)
	r.bones[1].position=sh
	for i in [1,0]:
		var foot=right if i else left
		foot.y-=.8
		var upper=center+Vector2(4 if i else -4,1)
		var knee=upper.lerp(foot,.51)+Vector2(4 if i else -3,0)
		folded(upper,knee,foot,8 if tank else 6,Color("2b2b44"),Color("525573"))
		r.bones[4+i].position=foot
		layer(9 if tank else 8,foot,0,1 if tank else .91)
	if not tank and r.variant==0:
		layer(17,center+Vector2(-7,-1),.52,.98)
	arm(1,sh+Vector2(6,3),b)
	if tank:layer(7,sh+Vector2(10,4),.1,.95)
	layer(6 if tank else 5,(sh+center)/2,tilt)
	var expression=4
	if mode in [26,42,73]:expression=12
	if mode in [35,53,61,64,74,77]:expression=13
	if mode in [63,66,69,75]:expression=14
	layer(0,face,tilt)
	if expression==4 and (r.clock+r.variant*760)%3400<105:
		for dx in [0,8]:
			bar(face+Vector2(dx-1.7,1),face+Vector2(dx+1.7,1),1.15,EDGE)
	else:layer(expression,face,tilt)
	if expression==4:
		bar(face+Vector2(3,7),face+Vector2(7,6.5),1.05,EDGE)
	layer(3 if tank else 1+r.variant,face,tilt)
	if not tank and r.variant==1:
		layer(15,face,tilt)
		layer(16,face,tilt,.89)
	arm(0,sh+Vector2(-6,4),a)
	if tank:layer(7,sh+Vector2(-10,4),-.16,1.06)
	if item>=0:r.prop(item,b.x,b.y)
	if mode==55:r.thought(5,-70)
	if mode==62 and r.t>=850 and r.t<965:
		bar(b+Vector2(0,-12),b+Vector2(0,12),2,Color.WHITE)
		bar(b+Vector2(-12,0),b+Vector2(12,0),2,Color.WHITE)
	if r.flash:
		for j in 7:
			var d=Vector2.from_angle(j*TAU/7+r.clock*.004)
			bar(sh+d*6,sh+d*(16+j%3*2),1.65,Color("fff1a6"))
		r.draw_circle(sh,6,Color("fffbdbd0"),true,-1,true)
	r=null
