class_name SPAStreamer #Sprite Player Audio Streamer
extends QuickSpritePlayer
@export var stream : AudioStream
var _in_progress : bool = false

func explode():
	if(_in_progress): return
	var audio_player : AudioStreamPlayer = AudioStreamPlayer.new()
	play()
	audio_player.stream = stream
	
	var explosion_finished := func():
		_in_progress = false
		audio_player.queue_free()

	add_child(audio_player)
	if(!audio_player.finished.is_connected(explosion_finished)): audio_player.finished.connect(explosion_finished)
	audio_player.play()
	_in_progress = true
