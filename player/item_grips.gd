extends RefCounted

const DEFAULT := {"position":Vector3.ZERO, "rotation":Vector3.ZERO, "scale":0.5, "curl":0.21}
const PROFILES := {
	"axe":{"position":Vector3(-0.013, 0.043, -0.084), "rotation":Vector3(-0.35, 0.08, -0.28), "scale":0.50, "curl":0.88},
	"spear":{"position":Vector3(-0.014, 0.031, -0.117), "rotation":Vector3(-1.04, 0.13, -0.16), "scale":0.50, "curl":0.94},
	"torch":{"position":Vector3(-0.018, 0.048, -0.081), "rotation":Vector3(-0.12, 0.0, -0.10), "scale":0.49, "curl":0.88},
	"wood":{"position":Vector3(-0.035, 0.054, -0.089), "rotation":Vector3(0.13, 0.0, 1.37), "scale":0.49, "curl":0.36},
	"berries":{"position":Vector3(-0.025, 0.047, -0.084), "rotation":Vector3.ZERO, "scale":0.55, "curl":0.42},
	"stone":{"position":Vector3(-0.027, 0.044, -0.089), "rotation":Vector3(0.10, 0.3, 0.16), "scale":0.46, "curl":0.46}
}

static func profile(id: String) -> Dictionary:
	return PROFILES.get(id, DEFAULT)
