extends "res://ui/paint.gd"
var level=1
var finish=3000
var baked=false
var wheels=[]
const LANDS=[preload("res://art/land1.png"),preload("res://art/land2.png"),preload("res://art/land3.png")]
func _ready():
	if level!=2:return
	for x in range(101,3000,320):
		var wheel=preload("res://levels/rotor.gd").new()
		wheel.position=Vector2(x,125)
		add_child(wheel)
		wheels.append(wheel)
func _draw():
	if baked:return
	for x in range(30,finish,320):
		if level!=2:
			draw_texture_rect(LANDS[level-1],Rect2(x-30,0,440,270),false)
		else:
			plate(x+32,113,79,148,"ffdb9c","512f35")
			for j in 4:rect(x+38+19*j,121,5,139,"a9693f")
			for j in 12:rect(x+65-4*j,77+4*j,14+j*8,5,"8c3433" if j%2 else "cd4e2e")
			plate(x+50,167,38,36,"383451","713826")
			rect(x+68,168,3,33,GOLD)
			rect(x+52,184,34,3,GOLD)
func _process(_dt):
	if not wheels or not is_visible_in_tree():return
	var r=get_parent()
	for wheel in wheels:
		wheel.visible=abs(wheel.position.x-r.camera-290)<530
		if wheel.visible:wheel.rotation=r.n*.00055
