extends RigidBody2D
class_name Mob

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var spawn_tween: Tween

func _ready() -> void:
	_play_spawn_animation()
	var animation_names: PackedStringArray = animated_sprite.sprite_frames.get_animation_names()
	if animation_names.is_empty():
		return
	var random_index := randi() % animation_names.size()
	animated_sprite.animation = animation_names[random_index]
	animated_sprite.play()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _play_spawn_animation() -> void:
	if is_instance_valid(spawn_tween):
		spawn_tween.kill()
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	scale = Vector2(0.7, 0.7)
	spawn_tween = create_tween()
	spawn_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	spawn_tween.parallel().tween_property(self, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
