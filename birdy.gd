extends CharacterBody2D

@onready var bird_visual: CanvasItem = $AnimatedSprite2D
var rainbow_material: ShaderMaterial
const GRAVITY : int = 1000
const Max_Velocity : int = 600
const Flap_Speed : int = -500
var Flying : bool = false
var Falling : bool = false
const START_POS = Vector2(100, 400)

func _ready():
	reset()
	var original_material = bird_visual.material as ShaderMaterial
	if original_material:
		rainbow_material = original_material.duplicate()
		bird_visual.material = rainbow_material

func reset():
	Falling = false
	Flying = false
	position = START_POS
	set_rotation(0)
	
func _physics_process(delta):
		if Flying or Falling:
			velocity.y += GRAVITY * delta
			
			if velocity.y > Max_Velocity:
				velocity.y = Max_Velocity
			if Flying:
				set_rotation(deg_to_rad(velocity.y * 0.05))
				$AnimatedSprite2D.play("new_animation")
			elif Falling:
				set_rotation(PI/2)
				$AnimatedSprite2D.stop()
			move_and_collide(velocity * delta)
		else:
			$AnimatedSprite2D.stop()

func flap():
	velocity.y = Flap_Speed

func set_star_visual(enabled: bool, flashing: bool = false):
	if rainbow_material == null:
		return
	rainbow_material.set_shader_parameter("rainbow_enabled", enabled)
	rainbow_material.set_shader_parameter("flash_enabled", flashing)
