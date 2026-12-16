extends CanvasLayer

signal restart

var death_messages: Array[String] = [
	"Too bad, I thought you were better.",
	"That's all you got? I expected better.",
	"Well, that was embarrassing.",
	"I've seen better flying from a brick.",
	"Maybe flying isn't your thing.",
	"Interesting strategy.",
	"You were doing so well...",
	"Let's pretend that didn't happen.",
	"The pipes won. Again.",
	"Skill issue.",
	"Have you considered staying on the ground?",
	"My grandmother flies better.",
	"Congratulations! You disappointed a bird.",
	"Even the icicles are laughing.",
	"You weren't supposed to see this one.",
	"The developer is disappointed.",
	"I wonder how many attempts this will take.",
]

func _on_restart_button_pressed() -> void:
	restart.emit()

func Random_Death_Message():
	$DeathMessageLabel.text = get_random_death_message()

func get_random_death_message() -> String:
	return death_messages.pick_random()
