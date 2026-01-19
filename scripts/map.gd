extends Node2D

@onready var ground: TileMapLayer = $Ground
@onready var overlay: TileMapLayer = $Overlay
@onready var player := get_parent().get_node("Player")

enum TileType {
	FLOOR,
	WALL,
	SPAWN
}

const MAP_WIDTH := 32
const MAP_HEIGHT := 32
const NOISE_DENSITY := 60
const CELLULAR_INTERACTIONS := 5 # the more the smoother
const SPAWN_RADIUS := 1 # 3x3 square

const TILE_SOURCE_ID := 0
const TILE_ATLAS := {
	TileType.FLOOR: Vector2i(8, 1),
	TileType.WALL:  Vector2i(5, 11),
	TileType.SPAWN:  Vector2i(15, 1)
}

var grid: Array = []

# ----- System -----
func _ready() -> void:
	randomize() #to randomise the seed for randi()

	init_grid()
	generate_noise(NOISE_DENSITY)
	carve_spawn_area()
	cellular_automata(CELLULAR_INTERACTIONS)
	draw_grid()
	player.global_position = ground.to_global(get_spawn_world_position())

func _process(delta: float) -> void:
	pass

func init_grid():
	grid.clear()

	for y in range(MAP_HEIGHT):
		var row := []
		for x in range(MAP_WIDTH):
			row.append(TileType.WALL)
		grid.append(row)

# ----- Functions -----
func generate_noise(noise_density: int):
	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			if randi() % 100 > noise_density:
				grid[y][x] = TileType.FLOOR
			else:
				grid[y][x] = TileType.WALL

# I manually set the spawn area to be a square
func carve_spawn_area():
	var center: Vector2i = get_spawn_center()
	#var spawn_x: int = center.x
	#var spawn_y: int = center.y
	
	for y in range(-1*SPAWN_RADIUS,2*SPAWN_RADIUS):
		for x in range(-1*SPAWN_RADIUS,2*SPAWN_RADIUS):
			grid[center.x+x][center.y+y] = TileType.FLOOR #it was SPAWN before
	
	#for y in range(MAP_HEIGHT):
		#for x in range(MAP_WIDTH):
			#if is_in_spawn_area(x, y):
				#grid[y][x] = TileType.FLOOR #it was SPAWN before

func cellular_automata(iterations: int):
	for i in range(iterations):
		var grid_copy = copy_grid(grid)
		
		for y in range(MAP_HEIGHT):
			for x in range(MAP_WIDTH):
				# Protect spawn area
				if is_in_spawn_area(x, y):
					#grid[y][x] = TileType.FLOOR #it was SPAWN before
					continue
					
				var wall_count := 0
				var is_border := false
				
				# Check neighbors
				for dy in range(-1, 2):  # -1, 0, 1
					for dx in range(-1, 2):
						if dx == 0 and dy == 0:
							continue
							
						var nx := x + dx
						var ny := y + dy
						
						if nx < 0 or ny < 0 or nx >= MAP_WIDTH or ny >= MAP_HEIGHT:
							is_border = true
						else:
							if grid_copy[ny][nx] == TileType.WALL:
								wall_count += 1
								
				# Apply CA rule
				if wall_count > 4 or is_border:
					grid[y][x] = TileType.WALL
				else:
					grid[y][x] = TileType.FLOOR

func draw_grid():
	ground.clear()
	overlay.clear()
	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			var cell := Vector2i(x, y)
			var tile_type: TileType = grid[y][x]

			#TODO: if cell is water, dont set it if I add another tilemaplayer as all water
			ground.set_cell(
				cell,
				TILE_SOURCE_ID,
				TILE_ATLAS[tile_type]
			)
	draw_spawn_overlay()


# ----- Helper functions -----

# This function returns the center of the map, necessary to generate the SPAWN
func get_spawn_center() -> Vector2i:
	return Vector2i(MAP_WIDTH / 2, MAP_HEIGHT / 2)

# To check if a coordinate is insite the safe SPAWN area
func is_in_spawn_area(x: int, y: int) -> bool:
	var center := get_spawn_center()
	return abs(x - center.x) <= SPAWN_RADIUS and abs(y - center.y) <= SPAWN_RADIUS

# This is to translate Tilemap coordinates into global coordinates so that I can spawn the player in the center
func get_spawn_world_position() -> Vector2:
	var cell := get_spawn_center()
	return ground.map_to_local(cell)

# Used to prevent reading the already changed cells, making the process more accurate
func copy_grid(original: Array) -> Array:
	var new_grid := []
	for row in original:
		new_grid.append(row.duplicate())
	return new_grid


enum SpawnTile {
	CORNER_NW,
	CORNER_N,
	CORNER_NE,
	CORNER_E,
	CORNER_SE,
	CORNER_S,
	CORNER_SW,
	CORNER_W,
	CENTER
}

const SPAWN_ATLAS := {
	SpawnTile.CORNER_NW: Vector2i(17, 9),
	SpawnTile.CORNER_N: Vector2i(18, 9),
	SpawnTile.CORNER_NE: Vector2i(19, 9),
	SpawnTile.CORNER_E: Vector2i(19, 10),
	SpawnTile.CORNER_SE: Vector2i(19, 11),
	SpawnTile.CORNER_S: Vector2i(18, 11),
	SpawnTile.CORNER_SW: Vector2i(17, 11),
	SpawnTile.CORNER_W: Vector2i(17, 10),
	SpawnTile.CENTER:  Vector2i(14, 8)
}

const SPAWN_OFFSETS := {
	SpawnTile.CORNER_NW: Vector2i(-1, -1),
	SpawnTile.CORNER_N: Vector2i(0, -1),
	SpawnTile.CORNER_NE: Vector2i(1, -1),
	SpawnTile.CORNER_E: Vector2i(1, 0),
	SpawnTile.CORNER_SE: Vector2i(1, 1),
	SpawnTile.CORNER_S: Vector2i(0, 1),
	SpawnTile.CORNER_SW: Vector2i(-1, 1),
	SpawnTile.CORNER_W: Vector2i(-1, 0),
	SpawnTile.CENTER: Vector2i(0, 0)
}

func draw_spawn_overlay():
	var center: Vector2i = get_spawn_center()
	for spawn_tile in SpawnTile.values():
		var position: Vector2i = center + SPAWN_OFFSETS[spawn_tile]
		overlay.set_cell(
			position,
			TILE_SOURCE_ID,
			SPAWN_ATLAS[spawn_tile]
		)
	
	
#TODO: replace the tiles so they are visually pleasing and match the layout
#TODO: add a chest that randomly spawns every time in dirt
#TODO: check draw_grid function
