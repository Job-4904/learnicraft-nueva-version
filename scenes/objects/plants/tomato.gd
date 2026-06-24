extends Node2D

var tomato_harvest_scene = preload("res://scenes/objects/plants/tomato_harvest.tscn")

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var watering_particles: GPUParticles2D = $WateringParticles
@onready var flowering_particles: GPUParticles2D = $FloweringParticles
@onready var growth_cycle_component: GrowthCycleComponent = $GrowthCycleComponent

var growth_state: DataTypes.GrowthStates = DataTypes.GrowthStates.Seed
var start_tomato_frame_offset: int = 6

func _ready() -> void:
	watering_particles.emitting = false
	flowering_particles.emitting = false
	
	if growth_cycle_component:
		growth_cycle_component.crop_maturity.connect(on_crop_maturity)
		growth_cycle_component.crop_harvesting.connect(on_crop_harvesting)

func _process(_delta: float) -> void:
	if growth_cycle_component:
		growth_state = growth_cycle_component.get_current_growth_state()
		sprite_2d.frame = growth_state + start_tomato_frame_offset
		
		if growth_state == DataTypes.GrowthStates.Maturity:
			flowering_particles.emitting = true

func ejecutar_accion_dron(accion: String) -> void:
	if accion.begins_with("Sembrar"):
		growth_state = DataTypes.GrowthStates.Seed
		sprite_2d.frame = growth_state + start_tomato_frame_offset
		return

	match accion:
		"Regar":
			if growth_cycle_component and not growth_cycle_component.is_watered:
				watering_particles.emitting = true
				await get_tree().create_timer(3.0).timeout
				watering_particles.emitting = false
				growth_cycle_component.is_watered = true
				
		"Fumigar":
			var estaba_emitiendo = flowering_particles.emitting
			flowering_particles.emitting = true
			await get_tree().create_timer(4.0).timeout
			
			if growth_state != DataTypes.GrowthStates.Maturity and not estaba_emitiendo:
				flowering_particles.emitting = false

		"Cosechar", "Eliminar", "Quitar":
			queue_free()

func on_crop_maturity() -> void:
	flowering_particles.emitting = true

func on_crop_harvesting() -> void:
	if tomato_harvest_scene:
		var tomato_harvest_instance = tomato_harvest_scene.instantiate() as Node2D
		get_parent().add_child(tomato_harvest_instance)
		tomato_harvest_instance.global_position = self.global_position
	queue_free()
