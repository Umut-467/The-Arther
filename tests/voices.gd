extends SceneTree
var bad=0
var checks=0
func _initialize():run.call_deferred()
func check(value,name):
	checks+=1
	if not value:
		print("FAIL ",name)
		bad+=1
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.p.folder="user://qa/dialogue/"
	DirAccess.make_dir_recursive_absolute(g.p.folder)
	g.p.fresh("test")
	g.enter_room()
	g.film(4,4)
	var m=g.movie
	var resources=[]
	for who in ["Jack","Track","Mena","Rossa","Satıcı","Muhafız","Değirmenci","Bob","Varron","Elena"]:
		g.mix.talk(who,167)
		var src=g.mix.voice.stream
		check(src!=null and src.get_length()>0 and not resources.has(src),who)
		resources.append(src)
		g.mix.tick(g.mix.stamp+170,true,false)
		check(not g.mix.voice.playing,who+" stop")
	for pair in [[4,200],[20,400],[40,700],[90,1000]]:
		m.lines=["Jack — "+"a".repeat(pair[0])]
		m.next_line()
		m.tick(1)
		check(m.figures[0].mouth>0 and g.mix.voice.playing,"mouth and voice")
		m.tick(pair[1]-2)
		check(m.shown<pair[0],"early")
		m.tick(1)
		check(m.shown==pair[0] and m.figures[0].mouth==0 and not g.mix.voice.playing,"end")
		m.tick(9000)
		check(m.line.length()==pair[0],"manual advance")
	m.lines=["Ekran — Uyarı"]
	m.next_line()
	m.tick(15)
	check(not g.mix.voice.playing,"silent monitor")
	g.mix.finish()
	print("TOTAL ",checks," FAILED ",bad)
	OS.delay_msec(270)
	quit(int(bad>0))
