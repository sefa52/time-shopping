extends StaticBody2D

@export var empty_texture: Texture2D
@export var full_texture: Texture2D
@export var spoil_speed_mult: float = 0.33
@export var interact_distance: float = 55.0

@onready var sprite: Sprite2D = $Sprite2D

var stored_items: Array[ItemInstance] = []
var is_hovered: bool = false

func _ready() -> void:
	add_to_group("storages")
	add_to_group("fridges")
	update_visual()

func _process(delta: float) -> void:
	for item in stored_items:
		item.tick(delta, spoil_speed_mult)
	if is_hovered:
		update_tooltip()

func is_player_near() -> bool:
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return true
	return global_position.distance_to(player.global_position) <= interact_distance

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if not is_player_near():
		return
		
	var hotbar = get_tree().get_first_node_in_group("hotbar")
	var fridge_ui = get_tree().get_first_node_in_group("fridge_ui")
	if hotbar == null:
		return
	
	var held: ItemInstance = hotbar.get_selected_item()
	
	# ПКМ — убрать еду из выбранного слота в холодильник
	if event.button_index == MOUSE_BUTTON_RIGHT:
		if held != null and held.data != null and held.data.can_go_in_fridge:
			if count_item_type(held.data) < held.data.max_fridge_count:
				stored_items.append(hotbar.remove_selected_item())
				update_visual()
				if fridge_ui != null and fridge_ui.current_fridge == self:
					fridge_ui.refresh()
				
	# ЛКМ — открыть окошко холодильника, чтобы выбрать нужный продукт
	elif event.button_index == MOUSE_BUTTON_LEFT:
		if fridge_ui != null:
			fridge_ui.open(self)

func update_tooltip() -> void:
	var tooltip = get_tree().get_first_node_in_group("tooltip")
	var hotbar = get_tree().get_first_node_in_group("hotbar")
	if tooltip == null or hotbar == null:
		return
	
	if not is_player_near():
		tooltip.show_text("Холодильник\n(Подойдите ближе)", self)
		return
		
	var held: ItemInstance = hotbar.get_selected_item()
	var lines: Array[String] = ["Холодильник (%d шт.)" % stored_items.size()]
	lines.append("[ЛКМ] Открыть")
	
	if held != null and held.data != null and held.data.can_go_in_fridge:
		lines.append("[ПКМ] Убрать в холодильник")
		
	tooltip.show_text("\n".join(lines), self)

func _on_area_2d_mouse_entered() -> void:
	is_hovered = true
	update_tooltip()

func _on_area_2d_mouse_exited() -> void:
	is_hovered = false
	var tooltip = get_tree().get_first_node_in_group("tooltip")
	if tooltip != null:
		tooltip.hide_tip(self)

func count_item_type(target_data: ItemData) -> int:
	var count = 0
	for item in stored_items:
		if item.data == target_data:
			count += 1
	return count

func update_visual() -> void:
	if stored_items.is_empty():
		if empty_texture != null:
			sprite.texture = empty_texture
	else:
		if full_texture != null:
			sprite.texture = full_texture
# Возвращает список всех товаров, которые сейчас лежат в этом холодильнике
func get_available_items() -> Array[ItemInstance]:
	return stored_items

# NPC забирает конкретный экземпляр товара из холодильника
func take_item(item: ItemInstance) -> bool:
	if stored_items.has(item):
		stored_items.erase(item)
		update_visual()
		var fridge_ui = get_tree().get_first_node_in_group("fridge_ui")
		if fridge_ui != null and fridge_ui.current_fridge == self:
			fridge_ui.refresh()
		return true
	return false
