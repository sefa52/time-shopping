extends CharacterBody2D

@export var speed: float = 120.0
@export var throw_force: float = 350.0 # Базовая сила броска
@export var push_force: float = 15.0   # Сила, с которой игрок пинает предметы на полу
@export var item_scene: PackedScene    # Сюда в Инспекторе кидаем item.tscn
@export var footprint_scene: PackedScene # Сюда кидаем footprint.tscn

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hand: Node2D = $Hand
@onready var held_sprite: Sprite2D = $Hand/HeldItemSprite

var hotbar: Node = null
var dirty_steps: int = 0
var dirty_color: Color = Color.WHITE
var step_distance_accum: float = 0.0
var attack_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("player")
	hotbar = get_tree().get_first_node_in_group("hotbar")

func _physics_process(delta: float) -> void:
	attack_cooldown = max(0.0, attack_cooldown - delta)
	
	# Прямая проверка нажатия E на любой раскладке клавиатуры
	if Input.is_physical_key_pressed(KEY_E) and attack_cooldown <= 0.0:
		attack_cooldown = 0.5
		use_held_item()
		
	var direction_x := Input.get_axis("ui_left", "ui_right")
	var direction_y := Input.get_axis("ui_up", "ui_down")
	var direction := Vector2(direction_x, direction_y)
	velocity = direction.normalized() * speed
	update_animations(direction_x, direction_y)
	handle_footprints(delta)
	move_and_slide()
	
	# Толкаем физические предметы (RigidBody2D), в которые уперся персонаж
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider is RigidBody2D:
			collider.apply_central_impulse(-collision.get_normal() * push_force)

	update_hand()

func update_hand() -> void:
	if hotbar == null:
		return
	hand.look_at(get_global_mouse_position())
	
	var current_item: ItemInstance = hotbar.get_selected_item()
	if current_item != null and current_item.data != null:
		held_sprite.texture = current_item.data.icon
		held_sprite.visible = true
	else:
		held_sprite.visible = false

func _input(event: InputEvent) -> void:
	var pressed_q = event is InputEventKey and event.pressed and event.physical_keycode == KEY_Q
	var pressed_rmb = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT
	
	if pressed_rmb:
		for fridge in get_tree().get_nodes_in_group("fridges"):
			if fridge.is_hovered:
				return
				
	if pressed_q or pressed_rmb:
		throw_item()

func use_held_item() -> void:
	if hotbar == null:
		return
		
	var held: ItemInstance = hotbar.get_selected_item()
	if held == null or held.data == null:
		return
	
	if held.data.tool_type == "knife":
		var all_npcs = get_tree().get_nodes_in_group("npcs")
		var nearest_npc: Node2D = null
		var min_dist: float = 60.0
		
		for npc in all_npcs:
			var d = global_position.distance_to(npc.global_position)
			if d <= min_dist:
				min_dist = d
				nearest_npc = npc
				
		if nearest_npc != null and nearest_npc.has_method("take_knife_hit"):
			nearest_npc.take_knife_hit()

func throw_item() -> void:
	if hotbar == null or item_scene == null:
		return
	
	var item_inst: ItemInstance = hotbar.remove_selected_item()
	if item_inst == null:
		return
	
	var thrown_item = item_scene.instantiate()
	thrown_item.instance = item_inst
	thrown_item.global_position = held_sprite.global_position
	get_parent().add_child(thrown_item)
	
	var throw_dir = (get_global_mouse_position() - global_position).normalized()
	var final_force = throw_force / max(item_inst.data.weight, 0.1)
	thrown_item.apply_central_impulse(throw_dir * final_force)

func step_in_puddle(color: Color) -> void:
	dirty_steps = 6
	dirty_color = color

func handle_footprints(delta: float) -> void:
	if dirty_steps > 0 and velocity.length() > 5.0 and footprint_scene != null:
		step_distance_accum += velocity.length() * delta
		if step_distance_accum >= 14.0:
			step_distance_accum = 0.0
			dirty_steps -= 1
			var fp = footprint_scene.instantiate()
			fp.global_position = global_position
			fp.rotation = velocity.angle()
			fp.modulate = dirty_color
			get_parent().add_child(fp)

func update_animations(dir_x: float, dir_y: float) -> void:
	if velocity.length() > 0:
		if abs(dir_y) > abs(dir_x):
			if dir_y > 0:
				animated_sprite.play("walk_down")
			else:
				animated_sprite.play("walk_up")
		else:
			if dir_x != 0:
				animated_sprite.play("walk_side")
				animated_sprite.flip_h = (dir_x < 0)
	else:
		animated_sprite.play("wink")
