extends CharacterBody2D

@export var speed: float = 30.0
@export var max_patience: float = 60.0
@export var item_scene: PackedScene
@export var downed_npc_scene: PackedScene # Сюда кинем downed_npc.tscn
@export var puddle_scene: PackedScene     # Сюда кинем puddle.tscn
@export var footprint_scene: PackedScene  # Сюда кинем footprint.tscn
@export var mood_textures: Array[Texture2D] = []

@onready var mood_sprite: Sprite2D = $MoodSprite

enum State { SHOPPING, BROWSING, GOING_TO_QUEUE, WAITING_AT_CASHIER, LEAVING, PANIC }
var state: State = State.SHOPPING
var browse_timer: float = 0.0

var basket: Array[ItemInstance] = []
var target_storage: Node2D = null
var desired_count: int = 1

var target_pos: Vector2 = Vector2.ZERO
var exit_pos: Vector2 = Vector2.ZERO
var patience: float = 60.0
var is_waiting_at_cashier: bool = false

var dirty_steps: int = 0
var dirty_color: Color = Color.WHITE
var step_distance_accum: float = 0.0

func _ready() -> void:
	add_to_group("npcs") # Чтобы игрок мог найти нас для удара на E
	speed = randf_range(24.0, 34.0)
	mood_sprite.visible = false
	patience = max_patience
	desired_count = randi_range(1, 5)
	
	var spawner = get_tree().get_first_node_in_group("spawner")
	exit_pos = spawner.global_position if spawner != null else global_position
	pick_next_storage()

func _physics_process(delta: float) -> void:
	match state:
		State.SHOPPING:
			move_towards(target_pos, speed)
			if global_position.distance_to(target_pos) < 35.0:
				velocity = Vector2.ZERO
				browse_timer = randf_range(1.5, 3.0)
				state = State.BROWSING
				
		State.BROWSING:
			velocity = Vector2.ZERO
			browse_timer -= delta
			if browse_timer <= 0.0:
				take_items_from_storage()
				
		State.GOING_TO_QUEUE:
			move_towards(target_pos, speed)
			if global_position.distance_to(target_pos) < 10.0:
				velocity = Vector2.ZERO
				state = State.WAITING_AT_CASHIER
				is_waiting_at_cashier = true
				mood_sprite.visible = true
				
		State.WAITING_AT_CASHIER:
			velocity = Vector2.ZERO
			patience -= delta
			update_mood_visual()
			if patience <= 0.0:
				get_angry_and_leave()
				
		State.LEAVING:
			move_towards(exit_pos, speed)
			if global_position.distance_to(exit_pos) < 10.0:
				queue_free()
				
		State.PANIC:
			move_towards(exit_pos, speed * 2.0)
			if global_position.distance_to(exit_pos) < 10.0:
				queue_free()
				
	handle_footprints(delta)

func move_towards(point: Vector2, current_speed: float) -> void:
	var dir = global_position.direction_to(point)
	velocity = dir * current_speed
	move_and_slide()

func take_knife_hit() -> void:
	GameManager.crimes_count += 1
	
	var cashier = get_tree().get_first_node_in_group("cashier")
	if cashier != null:
		cashier.leave_queue(self)
		
	if puddle_scene != null:
		var puddle = puddle_scene.instantiate()
		puddle.global_position = global_position
		get_parent().add_child(puddle)
		
	if downed_npc_scene != null:
		var body = downed_npc_scene.instantiate()
		body.global_position = global_position
		get_parent().add_child(body)
		
	drop_basket_items()
	queue_free()

func _on_vision_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("crime_evidence"):
		trigger_panic()

func _on_vision_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("crime_evidence"):
		trigger_panic()

func trigger_panic() -> void:
	if state == State.PANIC:
		return
	is_waiting_at_cashier = false
	var cashier = get_tree().get_first_node_in_group("cashier")
	if cashier != null:
		cashier.leave_queue(self)
	if mood_textures.size() >= 5:
		mood_sprite.texture = mood_textures[4]
		mood_sprite.visible = true
	drop_basket_items()
	state = State.PANIC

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

func pick_next_storage() -> void:
	var storages = get_tree().get_nodes_in_group("storages")
	var valid_storages: Array[Node2D] = []
	for s in storages:
		if s.has_method("get_available_items") and s.get_available_items().size() > 0:
			valid_storages.append(s)
	if valid_storages.is_empty() or basket.size() >= desired_count:
		if basket.is_empty():
			state = State.LEAVING
		else:
			go_to_cashier()
		return
	target_storage = valid_storages.pick_random()
	target_pos = target_storage.global_position + Vector2(randf_range(-14.0, 14.0), randf_range(8.0, 18.0))

func take_items_from_storage() -> void:
	if is_instance_valid(target_storage):
		var available: Array[ItemInstance] = target_storage.get_available_items()
		if available.size() > 0:
			var chosen: ItemInstance = available.pick_random()
			if target_storage.take_item(chosen):
				basket.append(chosen)
	if basket.size() < desired_count:
		pick_next_storage()
	else:
		go_to_cashier()

func go_to_cashier() -> void:
	var cashier = get_tree().get_first_node_in_group("cashier")
	if cashier != null:
		target_pos = cashier.join_queue(self)
		state = State.GOING_TO_QUEUE
	else:
		state = State.LEAVING

func move_to_queue_spot(new_spot: Vector2, _is_first: bool) -> void:
	target_pos = new_spot
	if state == State.WAITING_AT_CASHIER and global_position.distance_to(new_spot) > 10.0:
		is_waiting_at_cashier = false
		state = State.GOING_TO_QUEUE

func calculate_payment() -> int:
	var base_sum: int = 0
	for item in basket:
		if item != null and item.data != null:
			base_sum += item.data.price
	var ratio = patience / max_patience
	var mult: float = 1.0
	if ratio > 0.8: mult = 1.5
	elif ratio > 0.6: mult = 1.2
	elif ratio > 0.4: mult = 1.0
	elif ratio > 0.2: mult = 0.8
	else: mult = 0.5
	return int(round(base_sum * mult))

func update_mood_visual() -> void:
	if mood_textures.size() < 5:
		return
	var ratio = clamp(patience / max_patience, 0.0, 1.0)
	var index = 0
	if ratio > 0.8: index = 0
	elif ratio > 0.6: index = 1
	elif ratio > 0.4: index = 2
	elif ratio > 0.2: index = 3
	else: index = 4
	mood_sprite.texture = mood_textures[index]

func finish_shopping() -> void:
	is_waiting_at_cashier = false
	mood_sprite.visible = false
	basket.clear()
	state = State.LEAVING

func get_angry_and_leave() -> void:
	is_waiting_at_cashier = false
	var cashier = get_tree().get_first_node_in_group("cashier")
	if cashier != null:
		cashier.leave_queue(self)
	drop_basket_items()
	state = State.LEAVING

func drop_basket_items() -> void:
	if item_scene != null:
		for item_inst in basket:
			var dropped = item_scene.instantiate()
			dropped.instance = item_inst
			dropped.global_position = global_position + Vector2(randf_range(-12, 12), randf_range(-12, 12))
			get_parent().call_deferred("add_child", dropped)

	basket.clear()
