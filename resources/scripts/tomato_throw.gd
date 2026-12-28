extends SPAStreamer

var delete_timer : Timer

func _ready() -> void:
	delete_timer = Timer.new()
	delete_timer.timeout.connect(queue_free)
	delete_timer.wait_time = 5
	add_child(delete_timer)
	position = get_local_mouse_position()
	finished.connect(delete_timer.start)
	super._ready()
