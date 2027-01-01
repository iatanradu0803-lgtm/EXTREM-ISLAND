extends Button

signal slot_swapped(from: int, to: int)

var slot_index := 0

func _get_drag_data(_at: Vector2) -> Variant:
	var preview := Label.new()
	preview.text = text
	set_drag_preview(preview)
	return {"hotbar_slot":slot_index}

func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("hotbar_slot") and data.hotbar_slot != slot_index

func _drop_data(_at: Vector2, data: Variant) -> void:
	slot_swapped.emit(int(data.hotbar_slot), slot_index)
