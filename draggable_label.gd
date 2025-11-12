extends Control


# A draggable label used for the Diagram Labeler game.
# Students can drag this node over drop zones defined in the main scene.

## Exported properties
# The text shown on the label.
@export var label_text: String = "Label"
# The identifier of the target drop zone that this label should be placed on.
@export var target_zone_id: String = ""
# Maximum number of tries allowed when dropping this label (Immediate Feedback mode only).
# A value of -1 means unlimited tries.
@export var max_tries: int = 3


@onready var text_label: Label = $Label


## Runtime state variables
# Current number of remaining tries.
var current_tries: int
# Whether the label is currently locked and cannot be dragged.
var is_locked: bool = false
# Whether the label has been placed correctly.
var is_correct: bool = false
# The zone id over which the label was most recently dropped (used in Test mode).
var current_zone_id: String = ""
# The zone id of the drop zone currently being hovered by this label's Area2D.
var hovered_zone_id: String = ""

## Internal variables for drag logic
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	# Initialize the number of tries.
	current_tries = max_tries
	# Set the visible label text.
	text_label.text = label_text
	# Connect area signals to track which drop zone is being hovered.
	$Area2D.area_entered.connect(_on_area_entered)
	$Area2D.area_exited.connect(_on_area_exited)
	# Add this label to a group so the main scene can collect all labels easily.
	add_to_group("draggable_label")


func _on_area_entered(area: Area2D) -> void:
	# When entering a drop zone, remember its zone_id if provided.
	if area.has_meta("zone_id"):
		hovered_zone_id = str(area.get_meta("zone_id"))
		print(str(hovered_zone_id))
	elif area.get("zone_id") != null:
		hovered_zone_id = str(area.zone_id)


func _on_area_exited(area: Area2D) -> void:
	# When exiting a drop zone, clear the hover id. If overlapping multiple zones you may wish
	# to keep track of a list instead, but this simple approach suffices for singular zones.
	hovered_zone_id = ""

func _gui_input(event: InputEvent) -> void:
	
	# --- 1. HANDLE MOUSE BUTTON EVENTS (PRESS AND RELEASE) ---
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if is_locked: return
		# --- ON MOUSE PRESS (Start Drag) ---
		if event.is_pressed():
			_dragging = true
			_drag_offset = get_local_mouse_position()
			z_index = 1 # Bring to the front
			
			# This is your Step 2 logic
	#		text_label.text = "starting"
			
			# Consume the event so nothing else uses this click
			get_viewport().set_input_as_handled()

		# --- ON MOUSE RELEASE (Stop Drag) ---
		# This is your Step 4 logic
		else: # This means event.is_pressed() is false
			if _dragging: # Only run if we were dragging
				_dragging = false
				z_index = 0
				
				# This is the fix: set text to "dropped"
#				text_label.text = "dropped"
				enact_drop()
				
				# Notify the game controller
				var controllers := get_tree().get_nodes_in_group("game_controller")
				if controllers.size() > 0:
					var controller = controllers[0]
					if controller.has_method("register_label_drop"):
						controller.register_label_drop(self, hovered_zone_id)
				
				current_zone_id = hovered_zone_id
				
				# Consume the event
				get_viewport().set_input_as_handled()

	# --- 2. HANDLE MOUSE MOTION (While Dragging) ---
	# This is your Step 3 logic
	if event is InputEventMouseMotion and _dragging:
		
		# Move the control
		global_position = get_global_mouse_position() - _drag_offset
		
		# This is your "dragging" text logic
#		text_label.text = "dragging"
		
		# Consume the event
		get_viewport().set_input_as_handled()
	

func decrement_try() -> void:
	# Decrease the number of tries (immediate feedback mode only). Lock the label
	# if tries run out, otherwise give temporary feedback.
	if max_tries == -1:
		# Unlimited tries: do nothing.
		return
	current_tries -= 1
	if current_tries <= 0:
		mark_incorrect_final()
		is_locked = true
	else:
		# Highlight the label temporarily to indicate an incorrect placement.
		flash_color(Color(1, 0.5, 0.5))

func mark_correct() -> void:
	# Mark this label as correct, lock it, and provide visual feedback.
#	print ("mark_correct called")
	if is_correct:
		return
#	print ("mark_correct called2")
	is_correct = true
	is_locked = true
	flash_color(Color(0.5, 1, 0.5))

func mark_incorrect_final() -> void:
#	print ("mark_incorrect called")

	# Lock this label as incorrect when no tries remain (or after submission in test mode).
	is_correct = false
	is_locked = true
	flash_color(Color(1, 0.3, 0.3))

func flash_color(color: Color) -> void:
	# Change the panel's color briefly to provide feedback. After the delay, retain the
	# appropriate permanent color based on correctness state.
	modulate = color
	await get_tree().create_timer(0.5).timeout
	if is_correct:
		modulate = Color(0.5, 1, 0.5)
	elif is_locked and not is_correct:
		modulate = Color(1, 0.3, 0.3)
	else:
		# Reset to default color.
		modulate = Color(1, 1, 1)

func enact_drop():
	var controllers := get_tree().get_nodes_in_group("game_controller")
	print(controllers)
	if controllers.size() > 0:
		var controller = controllers[0]
		if controller.has_method("register_label_drop"):
			controller.register_label_drop(self, hovered_zone_id)
			# Record the zone id in case we are in test mode.
			current_zone_id = hovered_zone_id
	print ("dropped")
