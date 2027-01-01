extends PanelContainer

const SIZE := 4
const ITEMS = preload("res://inventory/items.json")

const ICONS := {
	"wood":preload("res://assets/item-icons/wood.png"),
	"stone":preload("res://assets/item-icons/stone.png"),
	"axe":preload("res://assets/item-icons/axe.png"),
	"spear":preload("res://assets/item-icons/spear.png"),
	"torch":preload("res://assets/item-icons/torch.png"),
	"berries":preload("res://assets/item-icons/berries.png")
}

var icons: Array[TextureRect] = []
var prior_held := ""
var slots: Array[String] = ["", "", "", ""]
var cells: Array[PanelContainer] = []
var keys: Array[Label] = []
var names: Array[Label] = []
var counts: Array[Label] = []
var idle_style := StyleBoxFlat.new()
var held_style := StyleBoxFlat.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#253029e8")
	background.set_corner_radius_all(9)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		background.set_content_margin(side, 7)
	add_theme_stylebox_override("panel", background)
	configure_style(idle_style, Color("#333f37"), Color("#617167"))
	configure_style(held_style, Color("#465747"), Color("#e7c68c"))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	for index in range(SIZE):
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(90, 72)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(cell)
		cells.append(cell)
		var content := VBoxContainer.new()
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_theme_constant_override("separation", 0)
		cell.add_child(content)
		keys.append(make_label(content, 11, Color("#d3ddce")))
		var art := TextureRect.new()
		art.custom_minimum_size.y = 33
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(art)
		icons.append(art)
		names.append(make_label(content, 12, Color("#f0f7ff")))
		counts.append(make_label(content, 10, Color("#c1ddf8")))

func configure_style(style: StyleBoxFlat, fill: Color, border: Color) -> void:
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)

func make_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func restore(saved_slots: Array, inventory: Dictionary) -> void:
	slots.fill("")
	for index in range(mini(saved_slots.size(), SIZE)):
		var id := str(saved_slots[index])
		if not slots.has(id) and int(inventory.get(id, 0)) > 0:
			slots[index] = id
	reconcile(inventory)

func reconcile(inventory: Dictionary) -> void:
	for index in range(SIZE):
		if int(inventory.get(slots[index], 0)) <= 0:
			slots[index] = ""
	for id in inventory:
		if int(inventory[id]) <= 0 or slots.has(id):
			continue
		var empty := slots.find("")
		if empty < 0:
			break
		slots[empty] = str(id)

func redraw(inventory: Dictionary, equipped: String, key_names: Array[String]) -> void:
	for index in range(SIZE):
		var id := slots[index]
		var count := int(inventory.get(id, 0))
		var held := not id.is_empty() and id == equipped
		keys[index].text = key_names[index]
		icons[index].texture = ICONS.get(id)
		names[index].text = str(ITEMS.data[id].name) if ITEMS.data.has(id) else "—"
		counts[index].text = "×%d  ·  In hand" % count if held else ("×%d" % count if count > 0 else "")
		cells[index].add_theme_stylebox_override("panel", held_style if held else idle_style)

	if equipped != prior_held:
		prior_held = equipped
		var active := slots.find(equipped)
		if active >= 0 and not equipped.is_empty():
			var icon := icons[active]
			icon.pivot_offset = icon.size * 0.5
			icon.scale = Vector2.ONE * 0.88
			create_tween().tween_property(icon, "scale", Vector2.ONE, 0.16)
