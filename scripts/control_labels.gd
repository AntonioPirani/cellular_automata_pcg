extends Control

@onready var label: Label = $Label

func _ready() -> void:
	_on_iterations_changed(GameState.CELLULAR_ITERATIONS)

	GameState.cellular_iterations_changed.connect(_on_iterations_changed)

func _on_iterations_changed(value: int) -> void:
	label.text = "Cellular Iterations: %d" % value
