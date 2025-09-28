extends Area2D
class_name Player

signal hit
signal sacrificed(position: Vector2) # Emitted when the player trades sacrifice points to purge creeps.

@export var speed: float = 400.0 # How fast the player will move (pixels/sec).

var screen_size: Vector2

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

const SACRIFICE_FLASH: StringName = &"sacrifice_flash"
const IDLE_PULSE: StringName = &"idle_pulse"

func _ready() -> void:
	screen_size = get_viewport_rect().size
	animation_player.animation_finished.connect(_on_animation_finished)
	animation_player.play(IDLE_PULSE)

func _process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var velocity := input_vector * speed
	if not input_vector.is_zero_approx():
		animated_sprite.play()
	else:
		animated_sprite.stop()

	if Input.is_action_just_pressed("ui_accept") and is_visible_in_tree():
		sacrificed.emit(position)

	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)

	if not input_vector.is_zero_approx():
		if input_vector.x != 0.0:
			animated_sprite.animation = "walk"
			animated_sprite.flip_v = false
			animated_sprite.flip_h = input_vector.x < 0.0
		elif input_vector.y != 0.0:
			animated_sprite.animation = "up"
			animated_sprite.flip_v = input_vector.y > 0.0


func _on_body_entered(_body: Node2D) -> void:
	hide() # Player disappears after being hit.
	hit.emit()
	collision_shape.set_deferred("disabled", true)

func start(pos: Vector2) -> void:
	position = pos
	show()
	collision_shape.disabled = false
	animation_player.play(IDLE_PULSE)

func flash_sacrifice() -> void:
	animation_player.play(SACRIFICE_FLASH)

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == SACRIFICE_FLASH:
		animation_player.play(IDLE_PULSE)
