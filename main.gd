
extends Node

@export var pipe_scene: PackedScene

var game_running: bool = false
var game_over: bool = false
var scroll: int = 0
var score: int = 0

const SCROLL_SPEED: int = 4

var screen_size: Vector2i
var ground_height: int
var pipes: Array = []
var pipe_range: int = 50


func _ready():
	screen_size = get_window().size
	ground_height = $Ground/Sprite2D.texture.get_height()

	if not $Ground.hit.is_connected(_on_ground_hit):
		$Ground.hit.connect(_on_ground_hit)

	if not $PipeTimer.timeout.is_connected(_on_pipetimer_timeout):
		$PipeTimer.timeout.connect(_on_pipetimer_timeout)

	if not $GameOver.restart.is_connected(_on_game_over_restart):
		$GameOver.restart.connect(_on_game_over_restart)

	new_game()


func new_game():
	$PipeTimer.stop()

	game_running = false
	game_over = false
	score = 0
	scroll = 0

	$Ground.position.x = 0
	$ScoreLabel.text = "SCORE: 0"
	$GameOver.hide()

	for pipe in pipes:
		if is_instance_valid(pipe):
			pipe.queue_free()

	pipes.clear()

	$Bird.reset()
	$Bird.flying = false
	$Bird.falling = false

	generate_pipes()


func _unhandled_input(event):
	if game_over:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if not game_running:
				start_game()
			elif $Bird.flying:
				$Bird.flap()


func start_game():
	game_running = true
	$Bird.flying = true
	$Bird.falling = false
	$Bird.flap()
	$PipeTimer.start()


func _process(_delta):
	if game_running:
		scroll += SCROLL_SPEED

		if scroll >= screen_size.x:
			scroll = 0

		$Ground.position.x = -scroll

		for pipe in pipes.duplicate():
			if is_instance_valid(pipe):
				pipe.position.x -= SCROLL_SPEED

				if pipe.position.x < -200:
					pipes.erase(pipe)
					pipe.queue_free()
			else:
				pipes.erase(pipe)

		check_top()


func _on_pipetimer_timeout():
	if game_running:
		generate_pipes()


func generate_pipes():
	if pipe_scene == null:
		push_error("Assign pipe_scene in Inspector!")
		return

	var pipe = pipe_scene.instantiate()

	var ground_top = screen_size.y - ground_height
	var middle = ground_top / 3.0 - 100

	pipe.position.x = screen_size.x + 100
	pipe.position.y = middle + randi_range(-pipe_range, pipe_range)

	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)

	add_child(pipe)
	pipe.add_to_group("pipes")
	pipes.append(pipe)


func scored():
	if game_running and not game_over:
		score += 1
		$ScoreLabel.text = "SCORE: " + str(score)


func check_top():
	if game_running and $Bird.position.y < 0:
		bird_hit()


func bird_hit():
	if game_running and not game_over:
		$Bird.flying = false
		$Bird.falling = true
		stop_game()


func _on_ground_hit():
	$Bird.flying = false
	$Bird.falling = false

	if game_running:
		stop_game()


func stop_game():
	if game_over:
		return

	game_running = false
	game_over = true

	$PipeTimer.stop()
	$Bird.flying = false
	$GameOver.show()


func _on_game_over_restart():
	new_game.call_deferred()
