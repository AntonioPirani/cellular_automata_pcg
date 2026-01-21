extends Node2D

@onready var water: TileMapLayer = $Water #water and map borders
@onready var ground: TileMapLayer = $Ground
@onready var overlay: TileMapLayer = $Overlay
@onready var player := get_parent().get_node("Player")

enum TileType {
	FLOOR,
	WALL,
	#SPAWN
}

const MAP_WIDTH := 32
const MAP_HEIGHT := 32
const NOISE_DENSITY := 60
const CELLULAR_INTERACTIONS := 10 # the more the smoother
const SPAWN_RADIUS := 1 # 1 -> 3x3 square

const TILE_SOURCE_ID := 0
const WATER_TILE_SOURCE_ID:= 2 # ID for the Water tileset

const TILE_ATLAS := {
	TileType.FLOOR: Vector2i(8, 1),
	TileType.WALL:  Vector2i(5, 11),
	#TileType.SPAWN:  Vector2i(15, 1)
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

	for x in range(MAP_WIDTH):
		var column := []
		for y in range(MAP_HEIGHT):
			column.append(TileType.WALL)
		grid.append(column)


# ----- Functions -----
func generate_noise(noise_density: int):
	for x in range(MAP_WIDTH):
		for y in range(MAP_HEIGHT):
			if randi() % 100 > noise_density:
				grid[x][y] = TileType.FLOOR
			else:
				grid[x][y] = TileType.WALL


# I manually set the spawn area to be a square
func carve_spawn_area():
	var center: Vector2i = get_spawn_center()
	for dx in range(-SPAWN_RADIUS, SPAWN_RADIUS + 1):
		for dy in range(-SPAWN_RADIUS, SPAWN_RADIUS + 1):
			var x := center.x + dx
			var y := center.y + dy
			if x >= 0 and y >= 0 and x < MAP_WIDTH and y < MAP_HEIGHT:
				grid[x][y] = TileType.FLOOR

# old for Y and X
#func carve_spawn_area():
	#var center: Vector2i = get_spawn_center()
	##var spawn_x: int = center.x
	##var spawn_y: int = center.y
	#for y in range(-1*SPAWN_RADIUS,2*SPAWN_RADIUS):
		#for x in range(-1*SPAWN_RADIUS,2*SPAWN_RADIUS):
			#grid[center.x+x][center.y+y] = TileType.FLOOR #it was SPAWN before
	##for y in range(MAP_HEIGHT):
		##for x in range(MAP_WIDTH):
			##if is_in_spawn_area(x, y):
				##grid[y][x] = TileType.FLOOR #it was SPAWN before

func cellular_automata(iterations: int):
	for i in range(iterations):
		var grid_copy = copy_grid(grid)

		for x in range(MAP_WIDTH):
			for y in range(MAP_HEIGHT):

				if is_in_spawn_area(x, y):
					#grid[y][x] = TileType.FLOOR #it was SPAWN before
					continue

				var wall_count := 0
				var is_border := false

				# Check neighbors
				for dx in range(-1, 2):
					for dy in range(-1, 2):
						if dx == 0 and dy == 0:
							continue

						var nx := x + dx
						var ny := y + dy

						if nx < 0 or ny < 0 or nx >= MAP_WIDTH or ny >= MAP_HEIGHT:
							is_border = true
						elif grid_copy[nx][ny] == TileType.WALL:
							wall_count += 1
				
				# CA rules
				if wall_count > 4 or is_border:
					grid[x][y] = TileType.WALL
				else:
					grid[x][y] = TileType.FLOOR


func draw_grid():
	water.clear()
	ground.clear()
	overlay.clear()

	var floor_cells: Array[Vector2i] = []

	for x in range(MAP_WIDTH):
		for y in range(MAP_HEIGHT):
			var cell := Vector2i(x, y)
			var tile_type: TileType = grid[x][y]

			if tile_type == TileType.FLOOR:
				floor_cells.append(cell)
			# with new Water layer i dont draw the walls anymore
			#if tile_type == TileType.WALL:
				#pass
				##ground.set_cell(cell, TILE_SOURCE_ID, TILE_ATLAS[TileType.WALL])
			#else:
				#floor_cells.append(cell)

	#autotiling using Godot's in built terrain system
	if floor_cells.size() > 0:
		ground.set_cells_terrain_connect(floor_cells, 0, 0) # first 0 is terrain_set, second 0 is terrain ID

	draw_water_underlay()
	draw_spawn_overlay()
	draw_map_borders()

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
	for column in original:
		new_grid.append(column.duplicate())
	return new_grid

# the following I used to create the overlay stones for the spawn area
# i tried with making a single tile but i'd have to replace the tileset and it's too late now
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
	
func draw_water_underlay():
	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			water.set_cell(
				Vector2i(x, y),
				WATER_TILE_SOURCE_ID,
				TILE_ATLAS[TileType.WALL]
			)

const NORTH_BORDER_OFFSET := -4
enum BorderTile {
	WALL,
	NORTH,
	NORTH_PLUS,
	EAST,
	SOUTH,
	WEST,
	CORNER
}

const BORDER_ATLAS := {
	BorderTile.WALL: Vector2i(1, 3),
	BorderTile.NORTH: Vector2i(1, 2),
	BorderTile.NORTH_PLUS: Vector2i(1, 1),
	BorderTile.EAST: Vector2i(0, 1),
	BorderTile.SOUTH: Vector2i(1, 0),
	BorderTile.WEST: Vector2i(2, 1),
	BorderTile.CORNER: Vector2i(1, 1)
}

func draw_map_borders():
	
	#top and bottom
	for x in range(0, MAP_WIDTH):
		water.set_cell(Vector2i(x, -1), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.WALL])
		water.set_cell(Vector2i(x, -2), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.WALL])
		water.set_cell(Vector2i(x, -3), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.NORTH])
		water.set_cell(Vector2i(x, NORTH_BORDER_OFFSET), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.NORTH_PLUS])
		water.set_cell(Vector2i(x, MAP_HEIGHT),  WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.SOUTH])

	# left & right
	for y in range(-4, MAP_HEIGHT):
		water.set_cell(Vector2i(-1, y), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.WEST])
		water.set_cell(Vector2i(MAP_WIDTH, y),  WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.EAST])

	#corners 
	water.set_cell(Vector2i(-1, NORTH_BORDER_OFFSET), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.CORNER]) # NW
	water.set_cell(Vector2i(MAP_WIDTH, NORTH_BORDER_OFFSET), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.CORNER]) # NE
	water.set_cell(Vector2i(-1, MAP_HEIGHT), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.CORNER]) # SW
	water.set_cell(Vector2i(MAP_WIDTH, MAP_HEIGHT), WATER_TILE_SOURCE_ID, BORDER_ATLAS[BorderTile.CORNER]) #SE


#TODO: add a chest that randomly spawns every time in dirt
#TODO: check draw_grid function
