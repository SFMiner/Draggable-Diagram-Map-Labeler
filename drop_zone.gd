@tool
extends Area2D

# A simple drop zone with a unique identifier. Draggable labels will
# check this identifier to determine whether they have been placed correctly.
@export var zone_id: String = ""

func _ready():
	if Engine.is_editor_hint():
		$Label.text = zone_id
		$Label.visible = true
	else:
		$Label.text = zone_id
		$Label.visible = false
