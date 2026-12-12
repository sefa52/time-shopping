extends CanvasLayer

@onready var slots: Array = $HBoxContainer.get_children()

var items: Array[ItemInstance] = [null, null, null]
var selected_index: int = 0

func _ready() -> void:
	update_ui()

func _process(delta: float) -> void:
	# Продукты в инвентаре тоже портятся со временем
	for item in items:
		if item != null:
			item.tick(delta, 1.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			selected_index = (selected_index + 1) % 3
			update_ui()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			selected_index = (selected_index + 2) % 3
			update_ui()

func add_item(item: ItemInstance) -> bool:
	for i in range(3):
		if items[i] == null:
			items[i] = item
			update_ui()
			return true
	return false

func get_selected_item() -> ItemInstance:
	return items[selected_index]

func remove_selected_item() -> ItemInstance:
	var item = items[selected_index]
	items[selected_index] = null
	update_ui()
	return item

func update_ui() -> void:
	for i in range(3):
		slots[i].set_item(items[i])
		slots[i].set_selected(i == selected_index)
