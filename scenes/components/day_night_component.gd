class_name DayNightComponent
extends CanvasModulate

@export var initial_day: int = 1:
	set(id):
		initial_day = id
		DayAndNight.initial_day = id
		DayAndNight.set_initial_time()

@export var initial_hour: int = 12:
	set(ih):
		initial_hour = ih
		DayAndNight.initial_hour = ih
		DayAndNight.set_initial_time()

@export var initial_minute: int = 30:
	set(im):
		initial_minute = im
		DayAndNight.initial_minute = im
		DayAndNight.set_initial_time()

@export var day_night_gradient_texture: GradientTexture1D

func _ready() -> void:
	DayAndNight.initial_day = initial_day
	DayAndNight.initial_hour = initial_hour
	DayAndNight.initial_minute = initial_minute
	DayAndNight.set_initial_time()
	DayAndNight.game_time.connect(on_game_time)

func on_game_time(time: float) -> void:
	var sample_value = 0.5 * (sin(time - PI * 0.5) + 1.0)
	color = day_night_gradient_texture.gradient.sample(sample_value)
