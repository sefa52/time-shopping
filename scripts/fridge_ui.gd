extends CanvasLayer

@onready var panel: PanelContainer = $Panel
@onready var grid: GridContainer = $Panel/VBoxContainer/Grid
@onready var close_btn: Button = $Panel/VBoxContainer/HBoxContainer/CloseButton

var current_fridge: Node = null

func _ready() -> void:
	panel.visible = false
	close_btn.pressed.connect(close)

func _process(_delta: float) -> void:
	# Если окно открыто, но игрок отошел от холодильника — закрываем автоматически
	if panel.visible and current_fridge != null:
		if not current_fridge.is_player_near():
			close()

func _unhandled_input(event: InputEvent) -> void:
	if panel.visible and event.is_action_pressed("ui_cancel"): # Закрыть на Esc
		close()

func open(fridge: Node) -> void:
	current_fridge = fridge
	panel.visible = true
	refresh()

func close() -> void:
	panel.visible = false
	current_fridge = null
	var tooltip = get_tree().get_first_node_in_group("tooltip")
	if tooltip != null:
		tooltip.hide_tip(self)

func refresh() -> void:
	# Очищаем старые кнопки
	for child in grid.get_children():
		child.queue_free()
		
	if current_fridge == null:
		return
		
	# Создаем кнопку с иконкой для каждого продукта в холодильнике
	for item in current_fridge.stored_items:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(36, 36)
		btn.icon = item.data.icon
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.expand_icon = true
		
		# При наведении показываем свежесть в Tooltip
		btn.mouse_entered.connect(func():
			var tooltip = get_tree().get_first_node_in_group("tooltip")
			if tooltip != null:
				tooltip.show_tip(item, self)
		)
		btn.mouse_exited.connect(func():
			var tooltip = get_tree().get_first_node_in_group("tooltip")
			if tooltip != null:
				tooltip.hide_tip(self)
		)
		
		# При клике забираем именно этот продукт в свободный слот инвентаря
		btn.pressed.connect(func():
			var hotbar = get_tree().get_first_node_in_group("hotbar")
			if hotbar != null and hotbar.add_item(item):
				current_fridge.stored_items.erase(item)
				current_fridge.update_visual()
				refresh()
		)
		grid.add_child(btn)
