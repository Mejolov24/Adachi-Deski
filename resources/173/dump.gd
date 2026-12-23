extends VideoStreamPlayer

var log_text : String ="""
[INFO] Starting Adachi deski...

[173] :: INFO :: transitions.core :: Finished processing state new exit callbacks.
[173] :: INFO :: transitions.core :: Finished processing state starting enter callbacks.
[173] :: INFO :: Listener 'default' bind to 192.168.1.173:1883
[173] :: INFO :: transitions.core :: Finished processing state starting exit callbacks.
[173] :: INFO :: transitions.core :: Finished processing state started enter callbacks.
[INFO] Starting NeuralModel Server...
[173] :: INFO :: neural.core Connection from 192.168.1.173:54418 on listener 'default'
[173] :: INFO :: transitions.core :: Finished processing state new exit callbacks.
[173] :: INFO :: transitions.core :: Executed callback '<bound method Session._on_enter_connected of Session(clientId=amqtt/WwnR1hcjzccl4nNi, state=connected)>'
[173] :: INFO :: transitions.core :: Finished processing state connected enter callbacks.
[173] :: INFO :: transitions.core :: Finished processing state new exit callbacks.
[173] :: INFO :: transitions.core :: Executed callback '<bound method Session._on_enter_connected of Session(clientId=CNA/Rei, state=connected)>'
[173] :: INFO :: transitions.core :: Finished processing state connected enter callbacks.

0.00.189.327 I srv    load_model: loading model './models/Rei_Adachi.gguf'
0.01.462.397 I cmn          init: threadpool init, n_threads = 8
0.01.784.193 I srv  server_run_i: model loaded
0.01.784.350 I srv  server_on_li: listening on http://127.0.0.1:173

[17:33:02.118] [INFO] ProcessHandlerX32::load_binary() path="./Adachi-Deski.bin"
[17:33:02.119] [WARN] loader: self-referential image detected (inode match: 0x00417F3C)
[17:33:02.119] [ERR ] stack_chk: buffer overflow in NeuralEncoder::read_header()
					  expected <= 128 bytes (0x80), received 172 bytes (0xAC)
					  overwrite starts at offset 0x00000080 (44 bytes past boundary)
[17:33:02.120] [CRIT] corrupted return address: 0x004012A0 -> 0xADADADAD
[17:33:02.120] [DEBUG] NeuralDecoder: dumping corrupted frame buffer...
[17:33:02.120] [DEBUG] dump source: NeuralEncoder::read_header()
[17:33:02.120] [DEBUG] buffer address: 0x7FFFDEAC
[17:33:02.120] [DEBUG] buffer size: 172 bytes (0xAC)
[17:33:02.120] [DEBUG] expected size: 128 bytes (0x80)
[17:33:02.120] [DEBUG] overflow region: offset 0x80 - 0xAC (44 bytes)
[17:33:02.120] [DEBUG] hexdump:

5a 7a 37 66 6e 66 64 23 7f 62 61 66 37 6c 67 66 79 66 73
 2d 1d 57 7f 66 37 60 76 64 72 23 7f 62 64 23 78 6d 7b 7a
 37 6c 79 66 37 74 76 7a 37 6c 62 77 39 09 5e 23 74 62 79
 6d 78 77 37 6f 72 62 61 66 37 77 7f 66 7a 23 7e 6d 37 77
 7f 66 37 6f 7e 6e 75 6c 37 6c 71 23 75 6a 79 62 65 7a 3
 67 76 77 76 2d 1d 6a 37 62 7a 23 63 6b 72 23 78 6d 7b 7a
 37 6c 79 66 37 74 7e 77 7f 23 67 6f 7e 66 65 70 3b 09 7e
 23 79 66 72 67 37 77 78 23 74 76 63 23 63 6b 72 6a 65 23
 60 6a 65 66 64 23 75 66 71 6c 65 66 37 77 7f 66 6e 23 78
 7b 7e 67 7e 79 72 2d 1d 50 7f 62 7b 6f 37 77 7f 66 6e 23
 75 66 37 65 65 66 72 67 37 65 65 6c 7a 23 76 23 71 6c 65
 66 61 66 65 23 7b 6c 79 64 72 71 37 77 7f 62 79 23 63 6b
 72 23 7e 6d 71 6a 79 77 72

[17:33:02.121] [ERR ] NeuralDecoder: unable to recover from exception
[17:33:02.121] [WARN] memory: non-zero data detected beyond header boundary
[17:33:02.121] [WARN] memory: frame contents do not match expected binary signature
[17:33:02.121] [CRIT] ProcessHandlerX32: terminating process (SIGSEGV)
[17:33:02.121] [INFO] writing log file to ./log.txt

"""

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if !event.pressed: return
			get_window().size = Vector2(512,512)
			get_window().borderless = true
			get_window().always_on_top = true
			
			play()
			$"Main GUI".visible = false


func _on_finished() -> void:
	var exe_dir = OS.get_executable_path().get_base_dir()
	var file_path = exe_dir.path_join("log.txt")

	var file = FileAccess.open(file_path, FileAccess.WRITE)

	file.store_string(log_text)
	file.close()
	
	get_tree().quit()


func _on_gui_input(event: InputEvent) -> void:
	pass # Replace with function body.
