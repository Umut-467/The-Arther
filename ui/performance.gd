extends "res://ui/paint.gd"
# Rendering clock, independent of game time. No per-frame strings or copies.
var game
var history=PackedFloat32Array()
var count=0
var last=0
var since=0
var total=0.
var slow=0
var info=""
var details=""
func _ready():
	history.resize(256)
	visible=false
	set_process(false)
func reset(enabled):
	count=0
	since=0
	last=0
	total=0
	slow=0
	visible=enabled
	set_process(enabled)
func _process(_dt):
	var at=Time.get_ticks_usec()
	if not last or at-last>2000000:
		last=at
		since=at
		return
	var ms=(at-last)*.001
	last=at
	history[count]=ms
	total+=ms
	count+=1
	if ms>33.33:slow+=1
	if at-since<1000000 and count<256:return
	var sorted=history.slice(0,count)
	sorted.sort()
	info="%d FPS   %.1f ms    p95 %.1f   >33 ms  %d"%[roundi(count*1000./maxf(.01,total)),total/count,sorted[ceili(.95*count)-1],slow]
	var mem=Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.
	details="Fizik %.1f ms   Çizim %d   %s   Düşman %d"%[Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),("%.1f MiB"%mem) if mem>0 else "RAM —",game.room.targets.size() if game.room else 0]
	since=at
	count=0
	total=0
	slow=0
	queue_redraw()
func _draw():
	if info=="":return
	plate(147,307,285,40,"102739e8","50668a")
	mid(info,149,311,281,10,MINT)
	mid(details,149,328,281,10,TEXT)
