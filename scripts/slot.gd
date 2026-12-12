extends Control

@onready var frame: TextureRect = $Frame
@onready var item_icon: TextureRect = $Frame/ItemIcon

var current_item: ItemInstance = null

func set_item(item: ItemInstance) -> void:
	current_item = item
	if item != null and item.data != null:
		item_icon.texture = item.data.icon
		item_icon.visible = true
	else:
		item_icon.texture = null
		item_icon.visible = false

func set_selected(is_selected: bool) -> void:
	var tween = create_tween()
	if is_selected:
		tween.tween_property(frame, "position:y", -4.0, 0.1)
	else:
		tween.tween_property(frame, "position:y", 0.0, 0.1)

func _process(_delta: float) -> void:
	if current_item != null:
		var tooltip = get_tree().get_first_node_in_group("tooltip")
		if tooltip != null and tooltip.current_target == self:
			tooltip.show_tip(current_item, self)

func _on_mouse_entered() -> void:
	if current_item != null:
		var tooltip = get_tree().get_first_node_in_group("tooltip")
		if tooltip != null:
			tooltip.show_tip(current_item, self)

func _on_mouse_exited() -> void:
	var tooltip = get_tree().get_first_node_in_group("tooltip")
	if tooltip != null:
		tooltip.hide_tip(self)
