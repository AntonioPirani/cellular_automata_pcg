extends CharacterBody2D

const SPEED = 100.0

# for the camera
var target_zoom: Vector2
const ZOOM_STEP := 0.5
const MIN_ZOOM := 0.5
const MAX_ZOOM := 4.0
const ZOOM_SPEED := 5.0  # the higher the faster interpolation
# ----

@onready var animated_sprite = $AnimatedSprite2D
@onready var cam: Camera2D = $Camera2D

var idle_timer: float = 0.0
const IDLE_TIMEOUT: float = 3.0

var is_busy := false

func _ready():
	target_zoom = cam.zoom

func _process(delta: float) -> void:
	cam.zoom = cam.zoom.lerp(target_zoom, ZOOM_SPEED * delta)

func _physics_process(delta: float) -> void:
	
	if is_busy:
		return
	
	var direction := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	
	if direction.length() > 0:
		direction = direction.normalized()
	
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		animated_sprite.play("walk")
		idle_timer = 0.0 # reset the timer if the player moves
		
		if direction.x != 0:
			animated_sprite.flip_h = direction.x < 0
	else:
		velocity = velocity.move_toward(Vector2.ZERO, SPEED)
		
		idle_timer += delta
		
		if idle_timer >= IDLE_TIMEOUT:
			animated_sprite.play("sleep")
		else:
			animated_sprite.play("idle")
	
	move_and_slide()

func _input(event: InputEvent) -> void:
	
	if is_busy:
		return

	if event.is_action_pressed("power_action"):
		trigger_power()
		
	elif event.is_action_pressed("dig_action"):
		trigger_dig()
		
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			zoom_in()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			zoom_out()


func trigger_power():
	is_busy = true
	velocity = Vector2.ZERO
	animated_sprite.play("power")

	await animated_sprite.animation_finished
	TransitionScreen.transition()
	await TransitionScreen.on_transition_finished
	reload_map()
	
func trigger_dig():
	is_busy = true
	velocity = Vector2.ZERO
	animated_sprite.play("dig")

	await animated_sprite.animation_finished

	TransitionScreen.transition()
	await TransitionScreen.on_transition_finished
	decrease_cellular_iterations()
	reload_map()

func reload_map():
	get_tree().reload_current_scene()

func decrease_cellular_iterations():
	GameState.CELLULAR_ITERATIONS = max(0, GameState.CELLULAR_ITERATIONS - 1)
	#print("from player, iterations: ", max(0, GameState.CELLULAR_ITERATIONS - 1))
	#print("from player, MAP: ", GameState.CELLULAR_ITERATIONS)


func zoom_in():
	target_zoom -= Vector2(ZOOM_STEP, ZOOM_STEP)
	target_zoom.x = clamp(target_zoom.x, MIN_ZOOM, MAX_ZOOM)
	target_zoom.y = clamp(target_zoom.y, MIN_ZOOM, MAX_ZOOM)

func zoom_out():
	target_zoom += Vector2(ZOOM_STEP, ZOOM_STEP)
	target_zoom.x = clamp(target_zoom.x, MIN_ZOOM, MAX_ZOOM)
	target_zoom.y = clamp(target_zoom.y, MIN_ZOOM, MAX_ZOOM)
