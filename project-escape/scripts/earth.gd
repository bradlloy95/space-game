extends Node2D

# 🌞 Assign in editor
@export var sun: Node2D

# ⚙️ Orbit behaviour
@export var orbit_speed_scale: float = 5.0

# 🎨 Orbit visual
@export var show_orbit: bool = true
@export var orbit_color: Color = Color(1, 1, 1, 0.15)
@export var orbit_width: float = 2.0
@export var orbit_smoothness: int = 64
@export var min_cam_zoom : float = 0.5
@export var max_cam_zoom : float = 5.5

const DEFAULT_SCALE = Vector2(1.0,1.0)
#@export var planet_scale : float = 1.0
var angle: float
var orbit_radius: float

func _ready():
	var set_scale = scale
	print(set_scale) 
	
	scale = DEFAULT_SCALE
	%Body.scale = set_scale
	
	add_to_group("Planets")
	if sun == null:
		push_error("Sun not assigned!")
		return
	
	#$Sprite2D.scale = Vector2(planet_scale, planet_scale)
	# Calculate orbit from starting position
	var offset = global_position - sun.global_position
	orbit_radius = max(offset.length(), 1.0) # prevent divide by zero
	
	angle = offset.angle()
	
	queue_redraw()

func _process(delta):
	
	
	if sun == null:
		return

	
	# Speed decreases with distance
	var speed = orbit_speed_scale / orbit_radius
	angle += speed * delta
	
	# Calculate new position
	var offset = Vector2(cos(angle), sin(angle)) * orbit_radius
	global_position = sun.global_position + offset
	
	queue_redraw()

func _draw():
	if not show_orbit or sun == null:
		return
	
	# Convert sun position to this node's local space
	var local_sun_pos = to_local(sun.global_position)
	
	# Draw orbit outline (no fill)
	draw_arc(
		local_sun_pos,
		(orbit_radius),
		0,
		TAU,
		orbit_smoothness,
		orbit_color,
		orbit_width
	)

func get_radius():
	var sprite = %Body
	return (sprite.texture.get_size().x * sprite.scale.x) / 2.0

	
