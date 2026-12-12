extends CanvasLayer

@onready var panel: PanelContainer = $PanelContainer
@onready var label: Label = $PanelContainer/InfoLabel

var current_target: Object = null

func _ready() -> void:
	panel.visible = false

func _process(_delta: float) -> void:
	if panel.visible:
		panel.global_position = get_viewport().get_mouse_position() + Vector2(14, 14)

func show_tip(item: ItemInstance, target: Object) -> void:
	if item == null or item.data == null:
		return
	current_target = target
	var text = item.data.item_name
	
	if item.data.is_perishable and item.data.spoil_time > 0.0:
		var freshness := int(ceil((item.time_left / item.data.spoil_time) * 100.0))
		if freshness > 60:
			text += "\nСвежесть: %d%%" % freshness
		elif freshness > 0:
			text += "\nПортится: %d%%" % freshness
		else:
			text += "\nИСПОРЧЕНО!"

	label.text = text
	panel.visible = true

func show_text(text: String, target: Object) -> void:
	current_target = target
	label.text = text
	panel.visible = true

func hide_tip(target: Object) -> void:
	if current_target == target:
		current_target = null
		panel.visible = false
