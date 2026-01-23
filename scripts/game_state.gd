extends Node

signal cellular_iterations_changed(value: int)

var CELLULAR_ITERATIONS: int = 5:
	set(value):
		CELLULAR_ITERATIONS = value
		cellular_iterations_changed.emit(value)
