extends Node
class_name Main

const SACRIFICE_COST: int = 3
const SACRIFICE_RADIUS: float = 200.0
const MOB_SPEED_MIN: float = 180.0
const MOB_SPEED_MAX: float = 300.0
const NEW_GAME_MESSAGE := "Gather sacrifice points... Space consumes 7 to offer them"

@export var mob_scene: PackedScene

var score: int = 0

@onready var player = $Player
@onready var hud = $HUD
@onready var score_timer: Timer = $ScoreTimer
@onready var mob_timer: Timer = $MobTimer
@onready var start_timer: Timer = $StartTimer
@onready var mob_spawn_location: PathFollow2D = $MobPath/MobSpawnLocation
@onready var start_position: Marker2D = $StartPosition
@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var ambient_animator: AnimationPlayer = $AmbientAnimator

var ritual_glow_tween: Tween

func _ready() -> void:
	player.sacrificed.connect(_on_player_sacrificed)
	ambient_animator.play("ambient_loop")

func game_over() -> void:
	score_timer.stop()
	mob_timer.stop()
	hud.show_game_over()

func new_game() -> void:
	score = 0
	player.start(start_position.position)
	start_timer.start()
	hud.update_score(score)
	hud.show_message(NEW_GAME_MESSAGE)
	get_tree().call_group("mobs", "queue_free")

func _on_score_timer_timeout() -> void:
	score += 1
	hud.update_score(score)

func _on_start_timer_timeout() -> void:
	mob_timer.start()
	score_timer.start()

func _on_mob_timer_timeout() -> void:
	var mob: RigidBody2D = mob_scene.instantiate()
	mob_spawn_location.progress_ratio = randf()
	mob.position = mob_spawn_location.position
	mob.scale *= 1 + score / 10.0
	var direction := mob_spawn_location.rotation + PI / 2.0
	direction += randf_range(-PI / 4.0, PI / 4.0)
	mob.rotation = direction

	var velocity := Vector2(randf_range(MOB_SPEED_MIN, MOB_SPEED_MAX), 0.0)
	mob.linear_velocity = velocity.rotated(direction)

	add_child(mob)

func _on_player_sacrificed(player_position: Vector2) -> void:
	player.flash_sacrifice()
	if score < SACRIFICE_COST:
		hud.show_message("You need %d sacrifice points" % SACRIFICE_COST)
		return

	score -= SACRIFICE_COST
	hud.update_score(score)
	var purged := 0
	for mob in get_tree().get_nodes_in_group("mobs"):
		if mob.position.distance_to(player_position) <= SACRIFICE_RADIUS:
			mob.queue_free()
			purged += 1

	if purged > 0:
		_flash_ritual_glow()
		var suffix := ""
		if purged != 1:
			suffix = "s"
		hud.show_message("Offering banished %d creep%s" % [purged, suffix])
	else:
		hud.show_message("The void accepts your sacrifice, but the creeps linger")

func _flash_ritual_glow() -> void:
	if is_instance_valid(ritual_glow_tween):
		ritual_glow_tween.kill()
	var base_color := canvas_modulate.color
	var flare_color := base_color.lightened(0.22)
	ritual_glow_tween = create_tween()
	ritual_glow_tween.tween_property(canvas_modulate, "color", flare_color, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	ritual_glow_tween.tween_property(canvas_modulate, "color", base_color, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
