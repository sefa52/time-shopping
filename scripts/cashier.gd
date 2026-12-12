extends StaticBody2D

@export var interact_distance: float = 65.0        # Дистанция, с которой игрок может работать за кассой
@export var queue_spacing: Vector2 = Vector2(0, 28) # На сколько пикселей и в какую сторону сдвигается каждый следующий в очереди (сейчас вниз по Y)

@onready var queue_start: Marker2D = $QueueStart

var queue: Array[Node2D] = []
var is_hovered: bool = false

func _ready() -> void:
	add_to_group("cashier")

func _process(_delta: float) -> void:
	if is_hovered:
		update_tooltip()

func is_player_near() -> bool:
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return true
	return global_position.distance_to(player.global_position) <= interact_distance

# NPC встает в очередь и получает свою точку ожидания
func join_queue(npc: Node2D) -> Vector2:
	if not queue.has(npc):
		queue.append(npc)
	var index = queue.find(npc)
	return get_spot_position(index)

# Если NPC не дождался и ушел сам — убираем его из очереди и двигаем остальных
func leave_queue(npc: Node2D) -> void:
	if queue.has(npc):
		queue.erase(npc)
		update_queue_positions()

# Считаем координаты места в очереди по номеру (0 = первый у кассы, 1 = второй и т.д.)
func get_spot_position(index: int) -> Vector2:
	return queue_start.global_position + queue_spacing * index

# Сообщаем всем стоящим в очереди, что пора сдвинуться вперед
func update_queue_positions() -> void:
	for i in range(queue.size()):
		if is_instance_valid(queue[i]):
			queue[i].move_to_queue_spot(get_spot_position(i), i == 0)

# Клик по кассе — обслуживаем первого покупателя
func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_player_near():
			return
		serve_first_customer()

func serve_first_customer() -> void:
	if queue.is_empty():
		return
	
	var first_npc = queue[0]
	# Проверяем, что первый покупатель уже дошел до кассы, а не бежит издалека
	if not first_npc.is_waiting_at_cashier:
		return
		
	var earned: int = first_npc.calculate_payment()
	GameManager.add_money(earned)
	
	queue.pop_front() # Убираем обслуженного из очереди
	first_npc.finish_shopping() # Отправляем к выходу
	update_queue_positions() # Двигаем очередь вперед
	update_tooltip()

func update_tooltip() -> void:
	var tooltip = get_tree().get_first_node_in_group("tooltip")
	if tooltip == null:
		return
	
	if not is_player_near():
		tooltip.show_text("Касса\n(Подойдите ближе)", self)
		return
	
	if queue.is_empty():
		tooltip.show_text("Касса\nОчередь пуста", self)
	elif queue[0].is_waiting_at_cashier:
		var pay = queue[0].calculate_payment()
		tooltip.show_text("Касса (в очереди: %d)\n[ЛКМ] Пробить товар: +%d монет" % [queue.size(), pay], self)
	else:
		tooltip.show_text("Касса\nПокупатель подходит...", self)

func _on_area_2d_mouse_entered() -> void:
	is_hovered = true
	update_tooltip()

func _on_area_2d_mouse_exited() -> void:
	is_hovered = false
	var tooltip = get_tree().get_first_node_in_group("tooltip")
	if tooltip != null:
		tooltip.hide_tip(self)
