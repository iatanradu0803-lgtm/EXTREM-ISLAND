extends CenterContainer

signal grant_requested(id: String, count: int)
signal protection_requested(enabled: bool)
signal close_requested
signal test_command(command: String)

var feedback: Label
var protection: CheckButton
var debug: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var card := PanelContainer.new()
	card.custom_minimum_size.x = 420
	add_child(card)
	var margins := MarginContainer.new()
	for side in ["top", "bottom", "left", "right"]:
		margins.add_theme_constant_override("margin_" + side, 16)
	card.add_child(margins)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margins.add_child(column)
	var heading := Label.new()
	heading.text = "ADMIN MODE"
	heading.add_theme_font_size_override("font_size", 23)
	column.add_child(heading)
	var description := Label.new()
	description.text = "Local testing · Four inventory slots"
	column.add_child(description)
	var actions := GridContainer.new()
	actions.columns = 2
	column.add_child(actions)
	add_grant(actions, "Add 10 wood", "wood", 10)
	add_grant(actions, "Add 10 stone", "stone", 10)
	add_grant(actions, "Add stone axe", "axe", 1)
	add_grant(actions, "Add wooden spear", "spear", 1)
	add_grant(actions, "Add hand torch", "torch", 1)
	add_grant(actions, "Add 3 berries", "berries", 3)
	command_button(actions, "Remove equipped stack", "remove")
	command_button(actions, "Infinite crafting resources", "materials")
	command_button(actions, "Fly on / off", "fly")
	command_button(actions, "No clip on / off", "noclip")
	command_button(actions, "Teleport to camp", "camp")
	command_button(actions, "Teleport to Station 04", "station")
	command_button(actions, "Set midday", "day")
	command_button(actions, "Set midnight", "night")
	command_button(actions, "Toggle rain", "weather")
	debug = Label.new()
	column.add_child(debug)
	protection = CheckButton.new()
	protection.text = "God Mode · Survival immunity"
	protection.toggled.connect(func(enabled: bool): protection_requested.emit(enabled))
	column.add_child(protection)
	feedback = Label.new()
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(feedback)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(func(): close_requested.emit())
	column.add_child(close)
	hide()

func add_grant(parent: Container, caption: String, id: String, count: int) -> void:
	var button := Button.new()
	button.text = caption
	button.pressed.connect(func(): grant_requested.emit(id, count))
	parent.add_child(button)

func command_button(parent: Container, caption: String, command: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): test_command.emit(command))
	parent.add_child(button)

func reset_feedback(god_mode: bool) -> void:
	protection.set_pressed_no_signal(god_mode)
	feedback.text = "God Mode is active." if god_mode else ""
