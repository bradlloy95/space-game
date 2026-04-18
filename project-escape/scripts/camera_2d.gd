extends Camera2D

@export var zoom_speed: float = 0.1
@export var min_zoom: float = 0.5
@export var max_zoom: float = 2.5
@export var centre : Vector2

@export var follow_speed: float = 5.0
@export var sun: Node2D

var targets: Array[Node2D] = []
var current_index: int = 0
var current_target: Node2D

func _ready():
	build_target_list()
	
	if targets.size() > 0:
		current_target = targets[0]

func build_target_list():
	targets.clear()
	
	# 🌞 Always first
	if sun:
		targets.append(sun)
	
	# 🪐 Then planets
	var planets = get_tree().get_nodes_in_group("Planets")
	
	# Optional: sort planets by distance from sun
	#planets.sort_custom(func(a, b):
		#return (a.global_position - sun.global_position).length() < (b.global_position - sun.global_position).length()
	#)
	
	targets.append_array(planets)

func _input(event):
	
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom -= Vector2(zoom_speed, zoom_speed)
		
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom += Vector2(zoom_speed, zoom_speed)
		
		# Clamp zoom
		zoom.x = clamp(zoom.x, min_zoom, max_zoom)
		zoom.y = clamp(zoom.y, min_zoom, max_zoom)
		
	if event.is_action_pressed("focus_next"):
		switch_target(1)
		print("e")
	if event.is_action_pressed("focus_prev"):
		switch_target(-1)

func switch_target(direction: int):
	if targets.size() == 0:
		return
	
	current_index = (current_index + direction) % targets.size()
	
	if current_index < 0:
		current_index = targets.size() - 1
	
	current_target = targets[current_index]
	
	# 🎯 Update zoom limits
	if current_target == sun:
		min_zoom = 0.5
		max_zoom = 2.5
	else:
		min_zoom = current_target.min_cam_zoom
		max_zoom = current_target.max_cam_zoom
	
	# 🔥 FIX: Force zoom to respect new limits
	zoom.x = clamp(zoom.x, min_zoom, max_zoom)
	zoom.y = clamp(zoom.y, min_zoom, max_zoom)
	
	print("changing target to " + current_target.name)
	

func _process(delta):
	if current_target == null:
		return
	#global_position = current_target.global_position
	global_position = global_position.lerp(
		current_target.global_position,
		follow_speed * delta
	)
	
