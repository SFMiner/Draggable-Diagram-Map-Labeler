extends Node2D

# Main controller script for the Diagram Labeler game.
# This script manages game modes, scoring, submission logic and UI updates.

enum Mode { IMMEDIATE, TEST }

# Select the game mode via the inspector. Immediate feedback mode evaluates
# each drop as soon as it happens. Test mode waits until the player presses
# Submit to evaluate all labels at once.
@export var game_mode: Mode = Mode.IMMEDIATE

# setget set_game_mode

# Initial score at the start of the game. Can be adjusted in the inspector.
@export var initial_score: int = 0

# Current score during gameplay.
var score: int

# A cached list of all draggable label instances.
var labels: Array = []

func _ready() -> void:
	# Reset score to the initial value and collect draggable labels from the scene.
	score = initial_score
	_cache_labels()
	# Connect the Submit button's pressed signal.
	$CanvasLayer/SubmitButton.pressed.connect(_on_submit_button_pressed)
	# Ensure the UI reflects the current mode and score.
	add_to_group("game_controller")
	_update_ui()

func _cache_labels() -> void:
	# Collect labels via the group for convenience. This makes it unnecessary to
	# manually assign each label in the inspector when instances are added.
	labels = get_tree().get_nodes_in_group("draggable_label")

func set_game_mode(value: Mode) -> void:
	# Change the game mode and update the UI accordingly.
	game_mode = value
	_update_ui()

func _update_ui() -> void:
	# Update labels that show the current score and mode.
	if has_node("CanvasLayer/ScoreLabel"):
		$CanvasLayer/ScoreLabel.text = "Score: %s" % score
	if has_node("CanvasLayer/ModeLabel"):
		var mode_text := "Immediate" if game_mode == Mode.IMMEDIATE else "Test"
		$CanvasLayer/ModeLabel.text = "Mode: %s" % mode_text
	# Show or hide the Submit button depending on the mode.
	if has_node("CanvasLayer/SubmitButton"):
		$CanvasLayer/SubmitButton.visible = (game_mode == Mode.TEST)

func register_label_drop(label: Node, overlapped_zone_id: String) -> void:
	# Called by DraggableLabel whenever a label is dropped. Evaluates placement
	# based on the current mode.
	print("register_label_drop called")
	if game_mode == Mode.IMMEDIATE:
		# Immediate feedback: evaluate correctness immediately.
		if overlapped_zone_id != "" and overlapped_zone_id == label.target_zone_id:
			# Correct placement: award points and lock the label.
			label.mark_correct()
			score += 1
		else:
			# Incorrect placement: decrement tries and possibly lock the label.
			label.decrement_try()
	else:
		# Test mode: just record the overlapped zone; evaluation happens on Submit.
		label.current_zone_id = overlapped_zone_id
	# Keep the score and UI updated.
	_update_ui()

func _on_submit_button_pressed() -> void:
	# Evaluate all labels at once in Test mode.
	if game_mode != Mode.TEST:
		return
	# Ensure we have an up-to-date list of labels (in case new ones were added).
	_cache_labels()
	for l in labels:
		if l.is_locked:
			continue
		var zone_id: String = l.current_zone_id
		if zone_id != "" and zone_id == l.target_zone_id:
			l.mark_correct()
			score += 1
		else:
			l.mark_incorrect_final()
	_update_ui()
