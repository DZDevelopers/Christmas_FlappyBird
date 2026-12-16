extends Node

@export var pipe_scene : PackedScene
@export var star_scene: PackedScene
const STAR_PIPE_CLEARANCE: float = 110.0
var game_running : bool
var game_over : bool
var scroll
var score
const SCROLL_SPEED : int = 4
var screen_size : Vector2i
var ground_height : int
var pipes : Array
const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 200
var star_active := false
var star_duration := 8.0
var stars: Array[Node2D] = []


# Called when the node enters the scene tree for the first time.
func _ready():
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$StarSpawnTimer.timeout.connect(_on_star_spawn_timer_timeout)
	new_game()

func new_game():
	#reset variables
	game_running = false
	game_over = false
	score = 0
	$ScoreLabel.text = "Score: " + str(score)
	scroll = 0
	$GameOver.hide()
	get_tree().call_group("pipes", "queue_free")
	pipes.clear()
	generate_pipes()
	$Birdy.reset()
	$StarSpawnTimer.stop()
	get_tree().call_group("stars", "queue_free")
	stars.clear()
	star_active = false
	$Birdy.set_star_visual(false)

func _input(event):
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				else:
					if $Birdy.Flying:
						$Birdy.flap()
						check_top()

func start_game():
	game_running = true
	$Birdy.Flying = true
	$Birdy.flap()
	$PipeTimer.start()
	$StarSpawnTimer.start(randf_range(10.0, 15.0))
	
func _process(delta):
	if game_running:
		scroll += SCROLL_SPEED
		
		if scroll >= screen_size.x:
			scroll = 0
		$Ground.position.x = -scroll
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED
		for i in range(stars.size() - 1, -1, -1):
			var star = stars[i]
			if not is_instance_valid(star):
				stars.remove_at(i)
				continue
			star.position.x -= SCROLL_SPEED
	# Remove stars that leave the screen
			if star.position.x < -100:
				star.queue_free()
				stars.remove_at(i)


func _on_pipe_timer_timeout() -> void:
	$PipeTimer.wait_time = randf_range(1.10, 1.85)
	generate_pipes()

func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(bird_hit.bind(pipe))
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)
	
func scored():
	score += 1
	$ScoreLabel.text = "Score: " + str(score)

func check_top():
	if $Birdy.position.y < 0:
		$Birdy.Falling = true
		stop_game()

func stop_game():
	if game_over:
		return
	$PipeTimer.stop()
	$Birdy.Flying = false
	game_running = false
	game_over = true
	$GameOver.Random_Death_Message()
	$GameOver.show()
	$StarSpawnTimer.stop()
	

func bird_hit(pipe: Node2D):
	if star_active:
		pipes.erase(pipe)
		pipe.queue_free()
		return
	$Birdy.Falling = true
	stop_game()
	
func _on_ground_hit():
	if star_active:
		return
	$Birdy.Falling = false
	stop_game()


func _on_game_over_restart() -> void:
	new_game()

func activate_star():
	star_active = true
	$Birdy.set_star_visual(true, false)
	await get_tree().create_timer(star_duration - 2.0).timeout
	if not star_active:
		return
	$Birdy.set_star_visual(true, true)
	await get_tree().create_timer(2.0).timeout
	if not star_active:
		return
	star_active = false
	$Birdy.set_star_visual(false)

func _on_star_spawn_timer_timeout():
	if not game_running:
		return
	generate_star()
	# Schedule the next star
	$StarSpawnTimer.start(randf_range(25.0, 35.0))
func generate_star():
		var star = star_scene.instantiate() as Node2D
		# Spawn outside the right edge of the screen
		star.position.x = get_safe_star_x(screen_size.x + PIPE_DELAY)
		# Random vertical position
		var min_y = 80.0
		var max_y = float(screen_size.y - ground_height) - 80.0
		star.position.y = randf_range(min_y, max_y)
		# Connect the collectible signal
		star.connect("collect", _on_star_collected.bind(star))
		add_child(star)
		stars.append(star)
		star.add_to_group("stars")

func _on_star_collected(star: Node2D):
	stars.erase(star)
	activate_star()

func get_safe_star_x(start_x: float) -> float:
	var candidate_x = start_x
	var moved = true
	while moved:
		moved = false
		for pipe in pipes:
			if not is_instance_valid(pipe):
				continue
			if absf(candidate_x - pipe.position.x) < STAR_PIPE_CLEARANCE:
				candidate_x = pipe.position.x + STAR_PIPE_CLEARANCE
				moved = true
	return candidate_x
