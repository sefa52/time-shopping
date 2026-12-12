extends RigidBody2D

@export var data: ItemData
@export var pickup_distance: float = 45.0 # Дистанция подбора

var instance: ItemInstance = null

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	# Если предмет заспавнился на уровне сам (а не выпал из рук) — создаем ему свежий таймер
	if instance == null and data != null:
		instance = ItemInstance.new(data)
	
	if instance != null and instance.data != null:
		sprite.texture = instance.data.icon

func _process(delta: float) -> void:
	if instance != null:
		instance.tick(delta, 1.0) # Портится с обычной скоростью
		# Если мышка прямо сейчас наведена на предмет — обновляем цифры секунд в реальном времени
		var tooltip = get_tree().get_first_node_in_group("tooltip")
		if tooltip != null and tooltip.current_target == self:
			tooltip.show_tip(instance, self)

func _on_mouse_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# Проверяем дистанцию до игрока
		var player = get_tree().get_first_node_in_group("player")
		if player != null and global_position.distance_to(player.global_position) > pickup_distance:
			return
			
		var hotbar = get_tree().get_first_node_in_group("hotbar")
		if hotbar != null and instance != null:
			if hotbar.add_item(instance):
				_on_mouse_area_mouse_exited() # Прячем подсказку при подборе
				queue_free()

func _on_mouse_area_mouse_entered() -> void:
	var tooltip = get_tree().get_first_node_in_group("tooltip")
	if tooltip != null and instance != null:
		tooltip.show_tip(instance, self)

func _on_mouse_area_mouse_exited() -> void:
	var tooltip = get_tree().get_first_node_in_group("tooltip")
	if tooltip != null:
		tooltip.hide_tip(self)
