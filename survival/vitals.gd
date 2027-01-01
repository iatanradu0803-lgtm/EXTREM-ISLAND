extends RefCounted

var god_mode := false
var health := 100.0
var hydration := 100.0
var temperature := 37.0
var food := 100.0
var stamina := 100.0

func restore(data: Dictionary) -> void:
	health = clampf(float(data.get("health", 100.0)), 1.0, 100.0)
	hydration = clampf(float(data.get("hydration", 100.0)), 0.0, 100.0)
	temperature = clampf(float(data.get("temperature", 37.0)), 31.0, 37.0)
	food = clampf(float(data.get("food", 100.0)), 0.0, 100.0)
	stamina = clampf(float(data.get("stamina", 100.0)), 0.0, 100.0)

func step(delta: float, sun: float, heat: float, sheltered: bool, sprinting: bool, wet: bool = false) -> void:
	if god_mode:
		return
	hydration = maxf(0.0, hydration - delta * (0.32 if sprinting else 0.20))
	food = maxf(0.0, food - delta * (0.12 if sprinting else 0.075))
	stamina = clampf(stamina + delta * (-15.0 if sprinting else 12.0), 0.0, 100.0)
	var daylight_warmth := smoothstep(-0.15, 0.40, sun)
	var target := clampf(32.4 + 4.6 * daylight_warmth + heat * 4.6 + (1.7 if sheltered else 0.0), 31.0, 37.0)
	temperature = move_toward(temperature, target, delta * (0.11 if target > temperature else 0.048))
	if wet and not sheltered:
		temperature = maxf(31.0, temperature - delta * 0.022)
	var damage := (0.48 if food <= 0.0 else 0.0) + (0.72 if hydration <= 0.0 else 0.0) + maxf(0.0, 35.0 - temperature) * 0.46
	if damage > 0.0:
		health = maxf(0.0, health - delta * damage)
	elif food >= 35.0 and hydration >= 60.0 and temperature >= 36.0:
		health = minf(100.0, health + delta * 0.32)

func drink() -> bool:
	if hydration >= 99.9:
		return false
	hydration = 100.0
	return true

func eat() -> bool:
	if food >= 99.9:
		return false
	food = minf(100.0, food + 28.0)
	return true

func snapshot() -> Dictionary:
	return {"health":health, "hydration":hydration, "temperature":temperature, "food":food, "stamina":stamina}
