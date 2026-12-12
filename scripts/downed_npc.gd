extends RigidBody2D

@export var drag_speed: float = 45.0 # Медленная скорость таскания (тяжелый!)
@export var max_drag_distance: float = 55.0

var is_being_dragged: bool = false

func _ready() -> void:
	add_to_group("crime_evidence")

func _on_drag_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var player = get_tree().get_first_node_in_group("player")
			var hotbar = get_tree().get_first_node_in_group("hotbar")
			# Начинаем тащить только если игрок рядом и активный слот пустой (свободные руки)
			if player != null and global_position.distance_to(player.global_position) <= max_drag_distance:
				if hotbar == null or hotbar.get_selected_item() == null:
					is_being_dragged = true
		else:
			is_being_dragged = false

func _input(event: InputEvent) -> void:
	# Если отпустили кнопку мыши в любом месте экрана — бросаем тело
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		is_being_dragged = false

func _physics_process(_delta: float) -> void:
	if is_being_dragged:
		var player = get_tree().get_first_node_in_group("player")
		if player == null or global_position.distance_to(player.global_position) > max_drag_distance * 1.4:
			is_being_dragged = false
			return
		# Тянем тело в сторону игрока
		var dir = global_position.direction_to(player.global_position)
		linear_velocity = dir * drag_speed
