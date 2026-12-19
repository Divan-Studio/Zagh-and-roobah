extends Control

@export var master_bus = AudioServer.get_bus_index("Master")
@export var music_bus = AudioServer.get_bus_index("Music")
@onready var master_slider = $SettingsPanel/CenterContainer/PanelContainer/VBoxContainer/HBoxContainer/MasterVolumeSlider.value
@onready var music_slider = $SettingsPanel/CenterContainer/PanelContainer/VBoxContainer/HBoxContainer2/MusicVolumeSlider.value

func _ready():
	$SettingsPanel.mouse_filter = MOUSE_FILTER_IGNORE
	
	$MenuAnimation.play("fade_in")
	load_settings()
	
	master_slider = db_to_linear(AudioServer.get_bus_volume_db(music_bus)) * 100.0
	music_slider = db_to_linear(AudioServer.get_bus_volume_db(master_bus)) * 100.0

func _on_play_button_pressed():
	$MenuAnimation.play("fade_out")
	await $MenuAnimation.animation_finished
	get_tree().change_scene_to_file("res://scenes/tests/loading_screen.tscn")

func _on_option_button_pressed():
	$SettingsPanel.mouse_filter = MOUSE_FILTER_PASS
	$AudioStreamPlayer2D.play()
	$AnimationPlayer.play("Options_fade_in")
	print("options")

func _on_BackButton_pressed():
	$SettingsPanel.mouse_filter = MOUSE_FILTER_IGNORE
	$AnimationPlayer.play("Options_fade_out")
	save_setting()

func _on_exit_button_pressed():
	print("👍")

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()


func _on_master_volume_slider_value_changed(value: float):
	var linear := value / 100.0
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(linear))


func _on_music_volume_slider_value_changed(value: float):
	var linear := value / 100.0
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(linear))

func save_setting():
	
	var config = ConfigFile.new()
	config.set_value("audio", "music_volume", music_slider)
	config.set_value("audio", "master_volume", master_slider)
	config.save("user://settings.cfg")

func load_settings():
	var music_vol = 80.0
	var master_vol = 70.0
	
	var config = ConfigFile.new()
	var err = config.load("user://settings.cfg")
	if err == OK:
		master_vol = config.get_value("audio", "master_volume", 80.0)
		music_vol = config.get_value("audio", "music_volume", 70.0)
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(master_vol))
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(music_vol))
	
	music_slider = music_vol
	master_slider = master_vol
