extends CharacterBody2D


# =========================================================
# 🎮 DRAG SYSTEM
# =========================================================
var is_dragging := false
var drag_start := Vector2.ZERO
var drag_current := Vector2.ZERO

@export var max_pull_distance := 100.0


# =========================================================
# ⛽ FUEL SYSTEM
# =========================================================
@export var max_fuel := 100.0
var current_fuel := 100.0
var current_burn_fuel := 0.0


# =========================================================
# 🚀 MOVEMENT
# =========================================================
var burn_direction := Vector2.ZERO
var is_burning := false
var has_launched := false

@export var acceleration := 150.0
@export var fuel_burn_rate := 40.0
@export var max_speed := 200.0


# =========================================================
# 🎨 UI
# =========================================================
@onready var power_bar = $PowerBar
@onready var fuel_bar = get_tree().get_first_node_in_group("fuel_bar")
@onready var speedo = get_tree().get_first_node_in_group("speedo")

# Trail (Line2D in main scene)
@onready var trail = get_tree().get_first_node_in_group("trail")
@export var max_trail_points := 120


# =========================================================
# 🟢 READY
# =========================================================
func _ready():
	velocity = Vector2.ZERO
	
	if power_bar:
		power_bar.visible = false
	
	if fuel_bar:
		fuel_bar.value = 100


# =========================================================
# 🖱 INPUT
# =========================================================
func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			
			if event.pressed:
				is_dragging = true
				drag_start = get_global_mouse_position()
				
				if power_bar:
					power_bar.visible = true
			
			else:
				if is_dragging:
					start_burn()
				
				is_dragging = false
				
				if power_bar:
					power_bar.visible = false


# =========================================================
# 🎯 DRAG UPDATE
# =========================================================
func _process(delta):
	
	# Keep UI upright
	if power_bar:
		power_bar.rotation = 0
	
	if is_dragging:
		drag_current = get_global_mouse_position()
		
		var drag_vector = drag_start - drag_current
		
		# Limit pull distance
		if drag_vector.length() > max_pull_distance:
			drag_vector = drag_vector.normalized() * max_pull_distance
			drag_current = drag_start - drag_vector
		
		var percent = (drag_vector.length() / max_pull_distance) * 100
		
		if power_bar:
			power_bar.value = percent
	
	# 🔥 redraw aiming line every frame
	queue_redraw()


# =========================================================
# 🚀 START BURN
# =========================================================
func start_burn():
	if current_fuel <= 0:
		return
	
	var drag_vector = drag_start - drag_current
	var power = clamp(drag_vector.length(), 0, max_pull_distance)
	
	if power <= 5:
		return
	
	burn_direction = drag_vector.normalized()
	
	# Convert pull → fuel usage
	var fuel_to_use = (power / max_pull_distance) * max_fuel
	fuel_to_use = min(fuel_to_use, current_fuel)
	
	current_burn_fuel = fuel_to_use
	is_burning = true
	has_launched = true
	
	# Rotate rocket to match direction
	rotation = burn_direction.angle() + PI / 2


# =========================================================
# ⚙ PHYSICS
# =========================================================
func _physics_process(delta):
	
	# -------------------------
	# 🚀 SPEED DISPLAY
	# -------------------------
	if speedo:
		speedo.text = str(snapped(velocity.length(), 0.1)) + " KMS"
	
	
	# -------------------------
	# 🚀 ACCELERATION
	# -------------------------
	if is_burning:
		
		var burn_ratio = current_burn_fuel / max_fuel
		var accel_force = acceleration * burn_ratio
		
		velocity += burn_direction * accel_force * delta
		
		# Fuel usage
		var fuel_used = fuel_burn_rate * delta
		
		current_burn_fuel -= fuel_used
		current_fuel -= fuel_used
		
		current_fuel = max(current_fuel, 0)
		
		if current_burn_fuel <= 0:
			current_burn_fuel = 0
			is_burning = false
		
		if fuel_bar:
			fuel_bar.value = (current_fuel / max_fuel) * 100
	
	
	# -------------------------
	# ☀️ GRAVITY (AFTER LAUNCH)
	# -------------------------
	if has_launched:
		
		var gravity_sources = get_tree().get_nodes_in_group("gravity_sources")
		
		for source in gravity_sources:
			
			var direction = source.global_position - global_position
			var distance = direction.length()
			
			# Prevent crazy forces near centre
			distance = max(distance, 50.0)
			
			# Smooth falloff
			var strength = source.gravity_strength / pow(distance, 1.5)
			
			var force = direction.normalized() * strength
			
			velocity += force * delta
	
	
	# -------------------------
	# 🧠 LIMIT SPEED
	# -------------------------
	velocity = velocity.limit_length(max_speed)
	
	
	# -------------------------
	# 🚀 MOVE
	# -------------------------
	move_and_slide()
	
	
	# -------------------------
	# ✨ TRAIL
	# -------------------------
	if trail:
		trail.add_point(trail.to_local(global_position))
		
		if trail.get_point_count() > max_trail_points:
			trail.remove_point(0)


# =========================================================
# 🎯 AIM DIRECTION DRAW
# =========================================================
func _draw():
	if is_dragging:
		
		var drag_vector = drag_start - drag_current
		
		if drag_vector.length() > max_pull_distance:
			drag_vector = drag_vector.normalized() * max_pull_distance
		
		var direction = drag_vector.normalized()
		var length = drag_vector.length() * 2.0
		
		var end_point = direction * length
		
		# Main line
		draw_line(Vector2.ZERO, end_point, Color(0.3, 0.8, 1.0, 0.9), 3.0)
		
		# Arrow head
		var side1 = direction.rotated(PI * 0.75) * 12
		var side2 = direction.rotated(-PI * 0.75) * 12
		
		draw_line(end_point, end_point + side1, Color.WHITE, 2)
		draw_line(end_point, end_point + side2, Color.WHITE, 2)
