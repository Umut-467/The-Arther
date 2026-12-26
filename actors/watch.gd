extends RefCounted
# Supplied frames look left. Local coordinates here look right, as in Rig.
const FRAMES=[
	preload("res://art/soldier_24.webp"),preload("res://art/soldier_23.webp"),
	preload("res://art/soldier_27.webp"),preload("res://art/soldier_26.webp")]
const CELLS=[Vector2i(42,47),Vector2i(42,64),Vector2i(46,64),Vector2i(36,64)]
const INK=Color("100e16")
const SCALE=4
static var sheets={}
var r

static func sheet(i):
	if sheets.has(i):return sheets[i]
	# Key only the exterior white background. Eyes, visor and crest stay opaque.
	var im=FRAMES[i].get_image()
	var size=CELLS[i]*SCALE
	im.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
	im.convert(Image.FORMAT_RGBA8)
	var stack:Array[Vector2i]=[]
	for x in size.x:
		stack.append(Vector2i(x,0))
		stack.append(Vector2i(x,size.y-1))
	for y in size.y:
		stack.append(Vector2i(0,y))
		stack.append(Vector2i(size.x-1,y))
	while stack:
		var v=stack.pop_back()
		var cell=Vector2i(v)/SCALE
		var visor_x=[0,6,11,3][i]
		if i!=0 and cell.y>=27 and cell.y<=44 and cell.x>=visor_x and cell.x<visor_x+20:continue
		var c=im.get_pixelv(v)
		if c.a==0 or minf(c.r,minf(c.g,c.b))<.64:continue
		im.set_pixelv(v,Color.TRANSPARENT)
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			if Rect2i(Vector2i.ZERO,size).has_point(v+d):stack.append(v+d)
	im.fix_alpha_edges()
	im.generate_mipmaps()
	sheets[i]=ImageTexture.create_from_image(im)
	return sheets[i]

func part(id,region,pivot,at,angle=0.,s=1.):
	r.draw_set_transform(at,angle,Vector2(-s,s))
	r.draw_texture_rect_region(sheet(id),Rect2(region.position-pivot,region.size),Rect2(region.position*SCALE,region.size*SCALE))
	r.draw_set_transform(Vector2.ZERO)

func arm(side,shoulder,hand):
	var bend=(shoulder+hand)*.5+Vector2(-1 if not side else 2,3)
	for w in [5.8,3.7]:
		var color=INK if w>4 else Color("ffe09c")
		r.draw_polyline(PackedVector2Array([shoulder,bend,hand]),color,w,true)
		r.draw_circle(bend,w*.5,color,true,-1,true)
	part(0,Rect2(0,31,9,8),Vector2(4,35),hand)
	r.bones[2+side].position=hand

func draw_guard(actor,center,sh,a,b,left,right,item):
	r=actor
	r.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var k=2 if r.kind==5 else r.variant
	var mode=r.mode
	var breath=sin(r.clock*.004+r.variant)*.45
	var scale=1.13 if k==0 else .97
	var full=Rect2(Vector2.ZERO,Vector2(CELLS[k]))
	var anchor=Vector2([19,19,23][k],full.size.y)
	if mode==0:
		# Feet stay planted and both arm silhouettes remain those of the source.
		var at=Vector2.ZERO
		r.draw_set_transform(at,0,Vector2(-scale,scale+breath/full.size.y))
		r.draw_texture_rect_region(sheet(k),Rect2(-anchor,full.size),Rect2(Vector2.ZERO,full.size*SCALE))
		r.draw_set_transform(Vector2.ZERO)
		r.bones[2].position=Vector2(-14,-13)
		r.bones[3].position=Vector2(13,-13)
		r.bones[6].position=Vector2(4,-19)
		r.bones[7].position=Vector2(0,-36)
		r=null
		return
	var tilt=sh.x*.027
	var head=r.bones[7].position
	var shift=Vector2(sh.x*.7,sh.y+32)
	var shoulder=Vector2(shift.x,-17+shift.y*.55)
	var waist=Vector2(center.x,-11+(center.y+19)*.52)
	var front=b
	var back=a
	if mode==35:
		tilt=-.17
		front=Vector2(17,-19+sin(r.t*.025)*7)
		back=Vector2(-19,-14+sin(r.t*.022)*6)
	elif mode==83:
		front=Vector2(15,-15)
		back=Vector2(-17,-21)
		tilt=-.14
	elif mode==82:
		front=Vector2(29,-23)
		back=Vector2(-7,-17)
	elif mode==26:
		front=Vector2(17,-16)
		back=Vector2(-18,-14)
		tilt=-.22
	elif mode==42:
		tilt=-.61
		head.x-=6
	for j in 2:
		var foot=right if j else left
		if mode==42:foot.x+=5
		var root=waist+Vector2(4 if j else -4,0)
		r.draw_line(root,foot,INK,7,true)
		r.bones[4+j].position=foot
		part(0,Rect2(8 if j else 18,38,11 if j else 14,9),Vector2(14 if j else 24,42),foot)
	arm(1,shoulder+Vector2(5,1),front)
	part(0,Rect2(11,27,16,12),Vector2(19,38),waist+Vector2(0,2),tilt,1.08)
	var face=Vector2(head.x-1,-35+(head.y+42)*.76)
	if mode==35:face.y-=2
	if k==0:
		part(0,Rect2(4,0,28,27),Vector2(19,13),face,tilt,1.13)
	else:
		part(3,Rect2(0,0,36,45),Vector2(16,30),face,tilt,.97)
		if k==2:part(2,Rect2(14,0,26,15),Vector2(23,30),face,tilt,.97)
	r.bones[7].position=face
	r.bones[6].position=shoulder
	if mode in [26,35,42,53,64,74]:
		var mouth=face+Vector2(0,11).rotated(tilt)
		r.draw_circle(mouth,1.9,INK,true,-1,true)
		r.draw_circle(mouth+Vector2(0,.7),1.,Color("ac493f"),true,-1,true)
	arm(0,shoulder-Vector2(6,0),back)
	if mode in [82,83]:
		if k==2:
			part(2,Rect2(0,32,11,31),Vector2(6,48),front,-.11)
		else:
			part(0,Rect2(32,2,10,33),Vector2(34,33),front,1.06 if mode==82 else .36)
	if item>=0:r.prop(item,b.x,b.y)
	if mode==55:r.thought(5,-70)
	if mode==62 and r.t>=850 and r.t<965:
		r.draw_line(b-Vector2(11,0),b+Vector2(11,0),Color.WHITE,2)
		r.draw_line(b-Vector2(0,11),b+Vector2(0,11),Color.WHITE,2)
	if r.flash:
		for j in 7:
			var d=Vector2.from_angle(j*TAU/7+r.clock*.004)
			r.draw_line(sh+d*6,sh+d*(16+j%3*2),Color("fff1a6"),1.65,true)
		r.draw_circle(sh,6,Color("fffbdbd0"),true,-1,true)
	r=null
